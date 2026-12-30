extends RefCounted

var endpoint := ""
var seat := 0
var invite := ""
var hashes := {}
var profiles := {1:1,2:2,3:3,4:4}
var authorized := {}
var roster_valid := false
var denied := false
var tls: TLSOptions
var address := "127.0.0.1"
var port := 19347
var network: SceneMultiplayer

func parse(code: String) -> bool:
	var pattern := RegEx.create_from_string("^wss://([a-zA-Z0-9][a-zA-Z0-9.-]{0,252}):([0-9]{1,5})(?:/[a-z0-9-]{1,40})?#([1-4])-([0-9a-f]{64})$")
	var match_code := pattern.search(code.strip_edges())
	if not match_code:
		return false
	var number := match_code.get_string(2).to_int()
	if number<=0 or number>65535:
		return false
	endpoint = match_code.get_string(0).get_slice("#",0)
	seat = match_code.get_string(3).to_int()
	invite = match_code.get_string(4)
	return true

func configure_client() -> bool:
	var ca_path := OS.get_environment("ECHOES_CA")
	if not ca_path.is_empty() and not OS.has_feature("web"):
		var ca := X509Certificate.new()
		if ca.load(ca_path)!=OK:
			return false
		tls = TLSOptions.client(ca)
	return true

func configure_host() -> bool:
	if OS.get_environment("ECHOES_ROSTER").is_empty() or not encrypt():
		return false
	refresh_roster()
	if not roster_valid:
		return false
	var bind_ip := OS.get_environment("ECHOES_BIND")
	if not bind_ip.is_empty():
		if not bind_ip.is_valid_ip_address():
			return false
		address = bind_ip
	# More than one group on a machine: each on its own port, behind the proxy.
	var own_port := OS.get_environment("ECHOES_PORT")
	if not own_port.is_empty():
		if not own_port.is_valid_int() or own_port.to_int()<1024 or own_port.to_int()>65535:
			return false
		port = own_port.to_int()
	return true

# The host encrypts by itself, unless whoever runs it says in so many words that
# a proxy in front does. The two together are a mistake: better not to start.
func encrypt() -> bool:
	var paths := [OS.get_environment("ECHOES_KEY"),OS.get_environment("ECHOES_CERT")]
	if OS.get_environment("ECHOES_TLS")=="proxy":
		return paths==["",""]
	if not OS.get_environment("ECHOES_TLS").is_empty() or "" in paths:
		return false
	var key := CryptoKey.new()
	var cert := X509Certificate.new()
	if key.load(paths[0])!=OK or cert.load(paths[1])!=OK:
		return false
	tls = TLSOptions.server(key,cert)
	return true

func read_roster() -> Dictionary:
	var roster := ConfigFile.new()
	if roster.load(OS.get_environment("ECHOES_ROSTER"))!=OK or not roster.has_section("seats"):
		return {}
	if roster.get_section_keys("seats").size()!=4:
		return {}
	var next := {}
	var identities := {}
	var mapped := roster.has_section("profiles")
	if mapped and roster.get_section_keys("profiles").size()!=4:
		return {}
	var valid := RegEx.create_from_string("^[0-9a-f]{64}$")
	for i in range(1,5):
		var digest = roster.get_value("seats",str(i),"")
		if not digest is String:
			return {}
		if digest!="disabled" and (digest.length()!=64 or not valid.search(digest) or digest in next.values()):
			return {}
		var number = roster.get_value("profiles",str(i),0) if mapped else i
		if not number is int or number<1 or number>999999999 or number in identities.values():
			return {}
		identities[i] = number
		next[i] = digest
	return {"verifiers":next,"profiles":identities}

func refresh_roster() -> Array:
	var next := read_roster()
	if next.is_empty():
		if roster_valid:
			push_warning("Invalid private roster. New admissions suspended.")
		roster_valid = false
		return []
	var changed := []
	for i in next.verifiers:
		if profiles[i]!=next.profiles[i] and hashes.get(i)==next.verifiers[i] and next.verifiers[i]!="disabled":
			if roster_valid:
				push_warning("Changing a profile requires a fresh invitation.")
			roster_valid = false
			return []
		if hashes.get(i)!=next.verifiers[i] or profiles[i]!=next.profiles[i]:
			changed.append(i)
	roster_valid = true
	hashes = next.verifiers
	profiles = next.profiles
	return changed

func setup(api: SceneMultiplayer,host: bool):
	network = api
	network.auth_timeout = 10
	if host:
		network.auth_callback = verify
		network.peer_authentication_failed.connect(cleanup)
		network.peer_disconnected.connect(cleanup)
	else:
		network.auth_callback = receive
		network.peer_authenticating.connect(identify)

func cleanup(id: int):
	authorized.erase(id)

func identify(id: int):
	if id==1:
		network.send_auth(1,("%d-%s"%[seat,invite]).to_ascii_buffer())

func verify(id: int,data: PackedByteArray):
	if authorized.has(id):
		return
	if data.size()==66 and data[1]==45:
		var number := data[0]-48
		var token := data.slice(2).get_string_from_ascii()
		if roster_valid and hashes.has(number) and hashes[number]!="disabled" and Crypto.new().constant_time_compare(token.sha256_buffer(),hashes[number].hex_decode()):
			authorized[id] = number
			network.send_auth(id,PackedByteArray([1]))
			network.complete_auth(id)
			return
	network.send_auth(id,PackedByteArray([0]))

func receive(id: int,data: PackedByteArray):
	if id==1 and data==PackedByteArray([1]):
		network.complete_auth(id)
	elif id==1:
		denied = true
		network.disconnect_peer(id)

func clear():
	if network:
		network.auth_callback = Callable()
		if network.peer_authenticating.is_connected(identify):
			network.peer_authenticating.disconnect(identify)
		for signal_name in [network.peer_authentication_failed,network.peer_disconnected]:
			if signal_name.is_connected(cleanup):
				signal_name.disconnect(cleanup)
	network = null
	invite = ""
	authorized.clear()
