extends RefCounted

var endpoint := ""
var seat := 0
var invite := ""
var hashes := {}
var authorized := {}
var tls: TLSOptions
var address := "127.0.0.1"
var network: SceneMultiplayer

func parse(code: String) -> bool:
	var pattern := RegEx.create_from_string("^wss://([a-zA-Z0-9][a-zA-Z0-9.-]{0,252}):([0-9]{1,5})#([1-4])-([0-9a-f]{64})$")
	var match_code := pattern.search(code.strip_edges())
	if not match_code:
		return false
	var port := match_code.get_string(2).to_int()
	if port<=0 or port>65535:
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
	var key := CryptoKey.new()
	var cert := X509Certificate.new()
	for name in ["ECHOES_KEY","ECHOES_CERT","ECHOES_ROSTER"]:
		if OS.get_environment(name).is_empty():
			return false
	if key.load(OS.get_environment("ECHOES_KEY"))!=OK or cert.load(OS.get_environment("ECHOES_CERT"))!=OK:
		return false
	var roster := ConfigFile.new()
	if roster.load(OS.get_environment("ECHOES_ROSTER"))!=OK:
		return false
	for i in range(1,5):
		var digest = roster.get_value("seats",str(i),"")
		if not digest is String or digest.length()!=64 or not digest.is_valid_hex_number(false) or digest in hashes.values():
			return false
		hashes[i] = digest
	var bind_ip := OS.get_environment("ECHOES_BIND")
	if not bind_ip.is_empty():
		if not bind_ip.is_valid_ip_address():
			return false
		address = bind_ip
	tls = TLSOptions.server(key,cert)
	return true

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
		if hashes.has(number) and Crypto.new().constant_time_compare(token.sha256_buffer(),hashes[number].hex_decode()):
			authorized[id] = number
			network.send_auth(id,PackedByteArray([1]))
			network.complete_auth(id)
			return
	network.send_auth(id,PackedByteArray([0]))

func receive(id: int,data: PackedByteArray):
	if id==1 and data==PackedByteArray([1]):
		network.complete_auth(id)
	elif id==1:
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
