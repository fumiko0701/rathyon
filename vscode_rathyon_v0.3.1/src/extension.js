const vscode = require('vscode');

let decorations = [];
let timeout = null;
let extensionUri = null;
let output = null;

const DEFAULTS = {
    flow: '#F20544', typeInt: '#F29F05', typeFloat: '#F2B807', typeBool: '#F26522',
    typeString: '#D94F04', typeList: '#A6290D', boolean: '#569CD6',
    builtin: '#F28705', import: '#C586C0', event: '#8C031C', preposition: '#BF4904',
    comment: '#6A9955', string: '#CE9178', number: '#B5CEA8',
    regionKeyword: '#FFCC00', regionEntrada: '#4CAF50',
    regionPassagem: '#FFCC00', regionSaida: '#F44336', regionCustom: '#F29F05'
};

const COLOR_SETTINGS_MAP = [
    { key: 'flow',           scope: 'keyword.control.flow.rathyon',           fontStyle: 'bold' },
    { key: 'typeInt',        scope: 'storage.type.int.rathyon',               fontStyle: 'bold' },
    { key: 'typeFloat',      scope: 'storage.type.float.rathyon',             fontStyle: 'bold' },
    { key: 'typeBool',       scope: 'storage.type.bool.rathyon',              fontStyle: 'bold' },
    { key: 'typeString',     scope: 'storage.type.string.rathyon',            fontStyle: 'bold' },
    { key: 'typeList',       scope: 'storage.type.list.rathyon',              fontStyle: 'bold' },
    { key: 'boolean',        scope: 'constant.language.boolean.rathyon',      fontStyle: 'bold' },
    { key: 'builtin',        scope: 'support.function.builtin.rathyon',       fontStyle: '' },
    { key: 'import',         scope: 'keyword.control.import.rathyon',         fontStyle: 'bold' },
    { key: 'event',          scope: 'keyword.other.event.rathyon',            fontStyle: 'bold' },
    { key: 'preposition',    scope: 'keyword.other.preposition.rathyon',      fontStyle: '' },
    { key: 'comment',        scope: 'comment.line.double-slash.rathyon',      fontStyle: 'italic' },
    { key: 'string',         scope: 'string.quoted.double.rathyon',           fontStyle: '' },
    { key: 'number',         scope: 'constant.numeric.rathyon',               fontStyle: '' },
    { key: 'regionKeyword',  scope: 'keyword.control.region.rathyon',         fontStyle: 'bold' },
    { key: 'regionKeyword',  scope: 'keyword.control.endregion.rathyon',      fontStyle: 'bold' },
    { key: 'regionKeyword',  scope: 'keyword.control.vaparatunel.rathyon',    fontStyle: 'bold' },
    { key: 'regionEntrada',  scope: 'entity.name.region.entrada.rathyon',     fontStyle: 'bold' },
    { key: 'regionPassagem', scope: 'entity.name.region.passagem.rathyon',    fontStyle: 'bold' },
    { key: 'regionSaida',    scope: 'entity.name.region.saida.rathyon',       fontStyle: 'bold' },
    { key: 'regionCustom',   scope: 'entity.name.region.rathyon',             fontStyle: 'bold' }
];

const MANAGED_SCOPES = new Set([
    ...COLOR_SETTINGS_MAP.map(m => m.scope),
    'storage.type.rathyon'
]);

function log(msg) {
    if (output) output.appendLine(`[${new Date().toISOString()}] ${msg}`);
}

function clearDecorations() {
    for (const d of decorations) { try { d.dispose(); } catch (_) {} }
    decorations = [];
}

function hashString(s) {
    let h = 0;
    for (let i = 0; i < s.length; i++) h = ((h << 5) - h + s.charCodeAt(i)) | 0;
    return Math.abs(h);
}

function colAfter(match, prefixLen) {
    const leading = match[1].length;
    const between = match[0].slice(leading + prefixLen);
    const sp = between.match(/^\s+/);
    return leading + prefixLen + (sp ? sp[0].length : 0);
}

function getRegionColors() {
    const cfg = vscode.workspace.getConfiguration('rathyon.colors');
    return {
        entrada:  cfg.get('regionEntrada',  DEFAULTS.regionEntrada),
        passagem: cfg.get('regionPassagem', DEFAULTS.regionPassagem),
        saida:    cfg.get('regionSaida',    DEFAULTS.regionSaida),
        custom:   cfg.get('regionCustom',   DEFAULTS.regionCustom)
    };
}

function updateDecorations(editor) {
    try {
        clearDecorations();
        if (!editor || editor.document.languageId !== 'rathyon') return;
        if (!extensionUri) return;

        const config = vscode.workspace.getConfiguration('rathyon');
        if (!config.get('regionHighlightEnabled', true)) return;

        const lines = editor.document.getText().split('\n');
        const stack = [];
        const regions = [];
        const regionStartLines = [];
        const keywordRanges = [];
        const reservedRanges = { entrada: [], passagem: [], saida: [] };
        const customRanges = [];

        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];

            const startM = line.match(/^(\s*)(#tunel)\s+(\w+)/);
            if (startM) {
                const depth = stack.length + 1;
                const name = startM[3];
                stack.push({ name, start: i, depth });
                regionStartLines.push({ line: i, depth });
                keywordRanges.push({ line: i, start: startM[1].length, len: 6 });
                const nameCol = colAfter(startM, 6);
                if (reservedRanges[name]) reservedRanges[name].push({ line: i, start: nameCol, len: name.length });
                else customRanges.push({ line: i, start: nameCol, len: name.length, name });
                continue;
            }

            const gotoM = line.match(/^(\s*)(#vaparatunel)\s+(\w+)/);
            if (gotoM) {
                const name = gotoM[3];
                keywordRanges.push({ line: i, start: gotoM[1].length, len: 12 });
                const nameCol = colAfter(gotoM, 12);
                if (reservedRanges[name]) reservedRanges[name].push({ line: i, start: nameCol, len: name.length });
                else customRanges.push({ line: i, start: nameCol, len: name.length, name });
                continue;
            }

            const endM = line.match(/^(\s*)(#toca)\b/);
            if (endM) {
                keywordRanges.push({ line: i, start: endM[1].length, len: 5 });
                if (stack.length > 0) {
                    const top = stack.pop();
                    regions.push({ name: top.name, start: top.start, end: i, depth: top.depth });
                }
            }
        }
        while (stack.length > 0) {
            const top = stack.pop();
            regions.push({ name: top.name, start: top.start, end: lines.length - 1, depth: top.depth });
        }

        const colorCfg = vscode.workspace.getConfiguration('rathyon.colors');
        const regionColors = getRegionColors();

        if (regions.length > 0) {
            const bgColor = config.get('regionBackground', 'rgba(255, 204, 0, 0.035)');
            const bg = vscode.window.createTextEditorDecorationType({ backgroundColor: bgColor, isWholeLine: true });
            decorations.push(bg);
            editor.setDecorations(bg, regions.map(r => new vscode.Range(
                new vscode.Position(r.start, 0),
                new vscode.Position(r.end, (lines[r.end] || '').length)
            )));
        }

        if (keywordRanges.length > 0) {
            const kwColor = colorCfg.get('regionKeyword', DEFAULTS.regionKeyword);
            const kwDeco = vscode.window.createTextEditorDecorationType({ color: kwColor, fontWeight: 'bold' });
            decorations.push(kwDeco);
            editor.setDecorations(kwDeco, keywordRanges.map(k =>
                new vscode.Range(k.line, k.start, k.line, k.start + k.len)));
        }

        for (const name of ['entrada', 'passagem', 'saida']) {
            const items = reservedRanges[name];
            if (items.length === 0) continue;
            const deco = vscode.window.createTextEditorDecorationType({ color: regionColors[name], fontWeight: 'bold' });
            decorations.push(deco);
            editor.setDecorations(deco, items.map(r =>
                new vscode.Range(r.line, r.start, r.line, r.start + r.len)));
        }

        if (customRanges.length > 0) {
            const palette = [regionColors.custom, '#F28705', '#BF4904'];
            const groups = new Map();
            for (const c of customRanges) {
                const color = palette[hashString(c.name) % palette.length];
                if (!groups.has(color)) groups.set(color, []);
                groups.get(color).push(c);
            }
            for (const [color, items] of groups) {
                const deco = vscode.window.createTextEditorDecorationType({ color, fontWeight: 'bold' });
                decorations.push(deco);
                editor.setDecorations(deco, items.map(c =>
                    new vscode.Range(c.line, c.start, c.line, c.start + c.len)));
            }
        }

        if (regionStartLines.length > 0) {
            const gutterTypes = new Map();
            for (const { depth } of regionStartLines) {
                const d = Math.min(depth, 5);
                if (!gutterTypes.has(d)) {
                    const iconPath = vscode.Uri.joinPath(extensionUri, 'media', `region-${d}.svg`);
                    const deco = vscode.window.createTextEditorDecorationType({ gutterIconPath: iconPath, gutterIconSize: 'contain' });
                    decorations.push(deco);
                    gutterTypes.set(d, deco);
                }
            }
            for (const [depth, deco] of gutterTypes) {
                const ranges = regionStartLines
                    .filter(r => Math.min(r.depth, 5) === depth)
                    .map(r => new vscode.Range(r.line, 0, r.line, 0));
                editor.setDecorations(deco, ranges);
            }
        }
    } catch (err) {
        log('updateDecorations erro: ' + err.message);
    }
}

async function applyTokenColors() {
    try {
        const cfg = vscode.workspace.getConfiguration('rathyon.colors');
        const editorCfg = vscode.workspace.getConfiguration('editor');
        const all = editorCfg.get('tokenColorCustomizations') || {};
        const langCfg = all['[rathyon]'] || {};
        const existingRules = Array.isArray(langCfg.textMateRules) ? langCfg.textMateRules : [];
        const preserved = existingRules.filter(r => !MANAGED_SCOPES.has(r.scope));

        const ourRules = COLOR_SETTINGS_MAP.map(m => {
            const color = cfg.get(m.key, DEFAULTS[m.key]);
            if (!color) return null;
            const settings = { foreground: color };
            if (m.fontStyle) settings.fontStyle = m.fontStyle;
            return { scope: m.scope, settings };
        }).filter(Boolean);

        const merged = [...preserved, ...ourRules];
        const newAll = { ...all, '[rathyon]': { ...langCfg, textMateRules: merged } };

        // Só escreve se mudou (evita reescrever settings.json a cada ativação)
        if (JSON.stringify(all['[rathyon]']) === JSON.stringify(newAll['[rathyon]'])) {
            log('applyTokenColors: nada a mudar.');
            return;
        }

        await editorCfg.update('tokenColorCustomizations', newAll, vscode.ConfigurationTarget.Global);
        log('applyTokenColors: ok (' + ourRules.length + ' regras).');
    } catch (err) {
        log('applyTokenColors erro: ' + err.message);
        vscode.window.showWarningMessage('Rathyon: falha ao aplicar cores: ' + err.message);
    }
}

function activate(context) {
    output = vscode.window.createOutputChannel('Rathyon');
    context.subscriptions.push(output);
    log('Ativando Rathyon 0.3.1');

    extensionUri = context.extensionUri;
    if (vscode.window.activeTextEditor) updateDecorations(vscode.window.activeTextEditor);

    applyTokenColors();

    context.subscriptions.push(
        vscode.window.onDidChangeActiveTextEditor(ed => updateDecorations(ed)),
        vscode.workspace.onDidChangeTextDocument(e => {
            if (e.document === vscode.window.activeTextEditor?.document) {
                if (timeout) clearTimeout(timeout);
                timeout = setTimeout(() => updateDecorations(vscode.window.activeTextEditor), 150);
            }
        }),
        vscode.workspace.onDidChangeConfiguration(e => {
            if (e.affectsConfiguration('rathyon')) {
                applyTokenColors();
                updateDecorations(vscode.window.activeTextEditor);
            }
        })
    );
}

function deactivate() { clearDecorations(); }

module.exports = { activate, deactivate };