// Two habits of the engine that cost little elsewhere and a great deal where
// the browser draws through Direct3D, that is on Windows. public_web.py puts
// this in the page; it is used on computers only, never on phones.
window.veilDesk = (() => {
	const report = {idle:0,wrong:0}, plain = WebGL2RenderingContext.prototype, open = HTMLCanvasElement.prototype.getContext;

	function tune(gl) {
		// 1. With a picture smaller than the window the engine also stretches the
		// depth, which nothing reads afterwards. Direct3D cannot do that: every
		// point went to the processor and back, 40 to 100 ms a frame.
		gl.blitFramebuffer = (a,b,c,d,e,f,g,h,mask,filter) => {
			if (!(mask&gl.COLOR_BUFFER_BIT) && (c-a!==g-e || d-b!==h-f)) return;
			plain.blitFramebuffer.call(gl,a,b,c,d,e,f,g,h,mask,filter);
		};

		// 2. For every material the engine first prepares a version able to do
		// everything, baked light and every kind of lamp included, then the lean
		// one it draws with. No baked light exists in this game, so the first is
		// never drawn, and Direct3D needed about two seconds for each. It is
		// recognised by the missing DISABLE_LIGHTMAP and is not prepared at all.
		const text = new WeakMap(), parts = new WeakMap(), idle = new WeakSet();
		const spare = source => source.includes('#define MAX_FORWARD_LIGHTS') && !source.includes('#define DISABLE_LIGHTMAP\n');
		let current = null;
		gl.shaderSource = (s,source) => { if (spare(source)) text.set(s,source); plain.shaderSource.call(gl,s,source); };
		gl.compileShader = s => { if (!text.has(s)) plain.compileShader.call(gl,s); };
		gl.getShaderParameter = (s,what) => what===gl.COMPILE_STATUS && text.has(s) ? true : plain.getShaderParameter.call(gl,s,what);
		gl.attachShader = (p,s) => { if (!parts.has(p)) parts.set(p,[]); parts.get(p).push(s); plain.attachShader.call(gl,p,s); };
		gl.linkProgram = p => {
			const both = parts.get(p) || [];
			if (both.length && both.every(s => text.has(s))) { idle.add(p); report.idle++; return; }
			for (const s of both) if (text.has(s)) plain.compileShader.call(gl,s);
			plain.linkProgram.call(gl,p);
		};
		gl.getProgramParameter = (p,what) => !idle.has(p) ? plain.getProgramParameter.call(gl,p,what) : what===gl.LINK_STATUS ? true : 0;
		gl.getUniformLocation = (p,name) => idle.has(p) ? null : plain.getUniformLocation.call(gl,p,name);
		gl.getUniformBlockIndex = (p,name) => idle.has(p) ? gl.INVALID_INDEX : plain.getUniformBlockIndex.call(gl,p,name);
		gl.uniformBlockBinding = (p,index,point) => { if (!idle.has(p)) plain.uniformBlockBinding.call(gl,p,index,point); };
		gl.useProgram = p => { current = p && idle.has(p) ? p : null; plain.useProgram.call(gl,current ? null : p); };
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
