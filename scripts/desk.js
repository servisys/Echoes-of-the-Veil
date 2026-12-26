// Habits of the engine that cost little elsewhere and a great deal where the
// browser draws through Direct3D, that is on Windows. public_web.py puts this
// in the page; it is used on computers only, never on phones.
window.veilDesk = (() => {
	// idle: versions left out; ready: programs prepared ahead that were used;
	// late: programs the engine had to wait for; wrong: must stay at zero.
	const report = {idle:0,ready:0,late:0,wrong:0,queue:0}, plain = WebGL2RenderingContext.prototype, open = HTMLCanvasElement.prototype.getContext;

	// The first lines of a version able to do everything, and those of the lean
	// ones this game draws with. What follows them is the same text.
	const lines = names => names.split(' ').map(n => `#define ${n}\n`).join('');
	const FULL = '#version 300 es\n'+lines('DISABLE_REFLECTION_PROBE USE_RADIANCE_MAP BASE_PASS APPLY_TONEMAPPING');
	const lean = names => '#version 300 es\n'+lines('DISABLE_LIGHTMAP DISABLE_LIGHT_DIRECTIONAL '+names);
	const FAR = 'DISABLE_LIGHT_OMNI ', REST = 'DISABLE_LIGHT_SPOT DISABLE_LIGHT_AREA ', PASS = 'DISABLE_REFLECTION_PROBE USE_RADIANCE_MAP ';
	const near = names => [FAR,''].map(omni => lean(omni+REST+PASS+names));
	const FLAT = near('BASE_PASS APPLY_TONEMAPPING');
	const LIT = near('SHADOW_MODE_PCF_5 BASE_PASS USE_ADDITIVE_LIGHTING APPLY_TONEMAPPING');
	const DEPTH = [lean(FAR+REST+'DISABLE_FOG')];

	function tune(gl) {
		// 1. With a picture smaller than the window the engine also stretches the
		// depth, which nothing reads afterwards. Direct3D cannot do that: every
		// point went to the processor and back, 40 to 100 ms a frame.
		gl.blitFramebuffer = (a,b,c,d,e,f,g,h,mask,filter) => {
			if (!(mask&gl.COLOR_BUFFER_BIT) && (c-a!==g-e || d-b!==h-f)) return;
			plain.blitFramebuffer.call(gl,a,b,c,d,e,f,g,h,mask,filter);
		};

		// 2. At the end of every frame the engine asks whether the scissor is on.
		// The answer came only after the browser had drawn the whole frame, so
		// the game and the drawing took turns. The page knows the answer.
		let scissor = plain.isEnabled.call(gl,gl.SCISSOR_TEST);
		gl.enable = what => { if (what===gl.SCISSOR_TEST) scissor = true; plain.enable.call(gl,what); };
		gl.disable = what => { if (what===gl.SCISSOR_TEST) scissor = false; plain.disable.call(gl,what); };
		gl.getParameter = what => what===gl.SCISSOR_TEST ? scissor : plain.getParameter.call(gl,what);

		// 3. For every material the engine first prepares a version able to do
		// everything, baked light and every kind of lamp included, then the lean
		// one it draws with. No baked light exists in this game, so the first is
		// never drawn, and Direct3D needed about two seconds for each. It is
		// recognised by the missing DISABLE_LIGHTMAP and is not prepared at all.
		//
		// 4. The lean ones are asked for when a thing is first seen, one by one,
		// and the picture stands still for each. Their text follows from the full
		// version, which comes when the material is made: the browser prepares
		// them in the background, and the engine finds them ready.
		const text = new WeakMap(), parts = new WeakMap(), idle = new WeakSet(), twins = new WeakMap(), waiting = new WeakSet();
		const spare = source => source.includes('#define MAX_FORWARD_LIGHTS') && !source.includes('#define DISABLE_LIGHTMAP\n');
		const parallel = gl.getExtension('KHR_parallel_shader_compile');
		const pool = new Map(), known = new Set(), queue = [], later = [];
		const most = Math.max(2,Math.min(6,(navigator.hardwareConcurrency || 4)>>1));
		let busy = [], timer = 0, current = null;

		function foresee(vertex,fragment) {
			if (!parallel || !vertex.startsWith(FULL) || !fragment.startsWith(FULL)) return;
			const v = vertex.slice(FULL.length), f = fragment.slice(FULL.length);
			const heads = f.includes('#define MODE_RENDER_DEPTH') ? DEPTH : f.includes('#define MODE_UNSHADED\n') ? FLAT : [...FLAT,...LIT];
			for (const head of heads) {
				queue.push([head+v,head+f]);
				// Below the full resolution the engine moves the last colours to a
				// pass of their own, and everything in sight changes version at once.
				const low = head.replace('#define APPLY_TONEMAPPING\n','');
				if (low!==head) later.push([low+v,low+f]);
			}
			work();
		}
		function build(vertex,fragment) {
			const p = plain.createProgram.call(gl);
			for (const [kind,source] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment]]) {
				const s = plain.createShader.call(gl,kind);
				plain.shaderSource.call(gl,s,source);
				plain.compileShader.call(gl,s);
				plain.attachShader.call(gl,p,s);
				plain.deleteShader.call(gl,s);
				known.add(source);
			}
			plain.linkProgram.call(gl,p);
			if (!pool.has(fragment)) pool.set(fragment,new Map());
			pool.get(fragment).set(vertex,p);
			return p;
		}
		// Only a few at a time, so that what the engine needs at once never waits
		// behind a long line.
		function work() {
			clearTimeout(timer);
			timer = 0;
			if (gl.isContextLost()) return;
			busy = busy.filter(p => !plain.getProgramParameter.call(gl,p,parallel.COMPLETION_STATUS_KHR));
			// One more at each turn: starting many together would hold up the drawing.
			// The spare ones go alone, once everything else is ready.
			if (queue.length ? busy.length<most : later.length && !busy.length) {
				const [vertex,fragment] = queue.shift() || later.shift();
				if (!pool.get(fragment)?.has(vertex)) busy.push(build(vertex,fragment));
			}
			report.queue = queue.length+later.length+busy.length;
			if (report.queue) timer = setTimeout(work,queue.length ? 8 : 60);
		}
		// Each program is given once. The place stays taken, also when the engine
		// came first, so that it is not prepared a second time.
		function take(vertex,fragment) {
			if (!pool.has(fragment)) pool.set(fragment,new Map());
			const p = pool.get(fragment).get(vertex);
			pool.get(fragment).set(vertex,null);
			return p && plain.getProgramParameter.call(gl,p,gl.LINK_STATUS) ? p : null;
		}

		// The engine asks whether each shader is good before saying which two go
		// together. For a text that is left out or prepared already the answer is
		// yes; it is compiled only if its program turns out to need it.
		gl.shaderSource = (s,source) => { text.set(s,source); plain.shaderSource.call(gl,s,source); };
		gl.compileShader = s => { const t = text.get(s); if (t && (known.has(t) || spare(t))) waiting.add(s); else plain.compileShader.call(gl,s); };
		gl.getShaderParameter = (s,what) => what===gl.COMPILE_STATUS && waiting.has(s) ? true : plain.getShaderParameter.call(gl,s,what);
		gl.attachShader = (p,s) => { if (!parts.has(p)) parts.set(p,[]); parts.get(p).push(s); plain.attachShader.call(gl,p,s); };
		gl.linkProgram = p => {
			const both = parts.get(p) || [], source = kind => text.get(both.find(s => plain.getShaderParameter.call(gl,s,gl.SHADER_TYPE)===kind)) || '';
			const vertex = source(gl.VERTEX_SHADER), fragment = source(gl.FRAGMENT_SHADER);
			if (spare(vertex) && spare(fragment)) {
				idle.add(p);
				report.idle++;
				foresee(vertex,fragment);
				return;
			}
			if (timer) work();
			const twin = take(vertex,fragment);
			if (twin) { twins.set(p,twin); report.ready++; return; }
			report.late++;
			for (const s of both) if (waiting.has(s)) { waiting.delete(s); plain.compileShader.call(gl,s); }
			plain.linkProgram.call(gl,p);
		};
		// From here on the program prepared ahead answers for the engine's own.
		const real = p => twins.get(p) || p;
		gl.getProgramParameter = (p,what) => !idle.has(p) ? plain.getProgramParameter.call(gl,real(p),what) : what===gl.LINK_STATUS ? true : 0;
		gl.getProgramInfoLog = p => plain.getProgramInfoLog.call(gl,real(p));
		gl.getUniformLocation = (p,name) => idle.has(p) ? null : plain.getUniformLocation.call(gl,real(p),name);
		gl.getUniformBlockIndex = (p,name) => idle.has(p) ? gl.INVALID_INDEX : plain.getUniformBlockIndex.call(gl,real(p),name);
		gl.getActiveUniform = (p,index) => idle.has(p) ? null : plain.getActiveUniform.call(gl,real(p),index);
		gl.uniformBlockBinding = (p,index,point) => { if (!idle.has(p)) plain.uniformBlockBinding.call(gl,real(p),index,point); };
		gl.useProgram = p => { current = p && idle.has(p) ? p : null; plain.useProgram.call(gl,current || !p ? null : real(p)); };
		gl.deleteProgram = p => { if (p && twins.has(p)) { plain.deleteProgram.call(gl,twins.get(p)); twins.delete(p); } plain.deleteProgram.call(gl,p); };
		// Counted for the readout and for the checks: it must stay at zero.
		for (const call of ['drawArrays','drawElements','drawArraysInstanced','drawElementsInstanced'])
			gl[call] = (...all) => { if (current) report.wrong++; else plain[call].apply(gl,all); };
	}

	HTMLCanvasElement.prototype.getContext = function(kind,...rest) {
		const gl = open.call(this,kind,...rest);
		if (gl && kind==='webgl2' && this.id==='canvas' && !Object.hasOwn(gl,'linkProgram')) tune(gl);
		return gl;
	};
	return report;
})();
