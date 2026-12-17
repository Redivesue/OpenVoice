// Local stand-in for the canvas runtime, only for previewing .dc.html files.
(function () {
  window.DCLogic = class DCLogic {
    constructor(props) { this.props = props || {}; this.state = {}; }
    setState(p) { Object.assign(this.state, typeof p === 'function' ? p(this.state) : p); if (this.__render) this.__render(); }
  };
  function lookup(path, scope) {
    if (path === 'true') return true; if (path === 'false') return false;
    if (/^-?\d+(\.\d+)?$/.test(path)) return +path;
    let v = scope; for (const k of path.split('.')) { if (v == null) return undefined; v = v[k]; } return v;
  }
  const ONE = /^\s*\{\{\s*([\w.$]+)\s*\}\}\s*$/;
  function interp(str, scope) {
    const m = str.match(ONE); if (m) return lookup(m[1], scope);
    return str.replace(/\{\{\s*([\w.$]+)\s*\}\}/g, (_, p) => { const v = lookup(p, scope); return v == null ? '' : String(v); });
  }
  function render(node, scope, out) {
    if (node.nodeType === 3) { out.appendChild(document.createTextNode(interp(node.nodeValue, scope))); return; }
    if (node.nodeType !== 1) return;
    const tag = node.localName;
    if (tag === 'sc-if') { if (interp(node.getAttribute('value') || '', scope)) for (const c of node.childNodes) render(c, scope, out); return; }
    if (tag === 'sc-for') {
      const list = interp(node.getAttribute('list') || '', scope) || []; const as = node.getAttribute('as') || 'item';
      list.forEach((item, i) => { const s = Object.assign(Object.create(scope), { [as]: item, $index: i }); for (const c of node.childNodes) render(c, s, out); });
      return;
    }
    const el = document.createElementNS(node.namespaceURI, tag);
    for (const a of node.attributes) {
      if (a.name.startsWith('hint-')) continue;
      if (/^on[a-z]/.test(a.name)) { const f = interp(a.value, scope); if (typeof f === 'function') { (el.__h = el.__h || {})[a.name.slice(2)] = f; } continue; }
      const v = interp(a.value, scope);
      if (a.name === 'value' && tag === 'input') { el.setAttribute('value', v == null ? '' : String(v)); continue; }
      if (a.name === 'disabled' || a.name === 'checked') { if (v && v !== 'false') el.setAttribute(a.name, ''); continue; }
      if (typeof v === 'function') continue;
      el.setAttribute(a.name, v == null ? '' : String(v));
    }
    for (const c of node.childNodes) render(c, scope, el);
    out.appendChild(el);
  }
  function bind(el, h) {
    el.__h = h || {}; el.__bound = el.__bound || {};
    for (const t of Object.keys(el.__h)) if (!el.__bound[t]) { el.__bound[t] = true; el.addEventListener(t, (e) => { const f = el.__h[t]; if (f) f(e); }); }
  }
  function adopt(n) { if (n.nodeType === 1) { const h = n.__h; bind(n, h); for (const c of n.childNodes) adopt(c); } return n; }
  function morph(a, b) {
    if (a.nodeType !== b.nodeType || a.nodeName !== b.nodeName || a.namespaceURI !== b.namespaceURI) { a.replaceWith(adopt(b)); return; }
    if (a.nodeType === 3) { if (a.nodeValue !== b.nodeValue) a.nodeValue = b.nodeValue; return; }
    for (const at of [...a.attributes]) if (!b.hasAttribute(at.name)) a.removeAttribute(at.name);
    for (const at of b.attributes) if (a.getAttribute(at.name) !== at.value) a.setAttribute(at.name, at.value);
    if (a.localName === 'input' && b.hasAttribute('value') && a.value !== b.getAttribute('value')) a.value = b.getAttribute('value');
    bind(a, b.__h);
    morphChildren(a, b);
  }
  function morphChildren(a, b) {
    const nb = [...b.childNodes]; const na = [...a.childNodes];
    for (let i = 0; i < nb.length; i++) { if (i < na.length) morph(na[i], nb[i]); else a.appendChild(adopt(nb[i])); }
    for (let i = nb.length; i < na.length; i++) na[i].remove();
  }
  window.addEventListener('DOMContentLoaded', () => {
    const xdc = document.querySelector('x-dc');
    const helmet = xdc.querySelector('helmet');
    if (helmet) { for (const c of [...helmet.childNodes]) document.head.appendChild(c); helmet.remove(); }
    const tpl = document.createElement('template'); tpl.innerHTML = xdc.innerHTML; xdc.remove();
    const scr = document.querySelector('script[data-dc-script]');
    const spec = JSON.parse(scr.getAttribute('data-props') || '{}');
    const q = new URLSearchParams(location.search); const props = {};
    for (const [k, v] of Object.entries(spec)) { if (k[0] === '$') continue; props[k] = q.has(k) ? (v.editor === 'boolean' ? q.get(k) === 'true' : q.get(k)) : v.default; }
    const Component = new Function('DCLogic', scr.textContent + '\nreturn Component;')(window.DCLogic);
    const comp = new Component(props); comp.props = props;
    const root = document.createElement('div'); root.id = 'dc-root'; document.body.prepend(root);
    comp.__render = () => { const vals = comp.renderVals(); const frag = document.createElement('div'); for (const c of tpl.content.childNodes) render(c, vals, frag); morphChildren(root, frag); };
    comp.__render();
    window.__comp = comp;
    if (comp.componentDidMount) comp.componentDidMount();
  });
})();
