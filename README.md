# Materiais auxiliares do Rathyon

Esta branch reúne arquivos usados junto com o interpretador, que está na branch [main](https://github.com/fumiko0701/rathyon/tree/main).

## O que há nesta branch

- `t/`: programas `.ra` para testar manualmente. O guia está em [t/README_TESTES.md](t/README_TESTES.md).
- `tests/`: testes automatizados em Python.
- `RathyonInstaller/`: arquivos do instalador para Windows.
- `vscode_rathyon_v0.2.0/`: extensão do VS Code.

Esta branch não contém `rathyon.py` nem `src/`. Para executar os programas e testes, coloque as pastas `t/` e/ou `tests/` na raiz de uma cópia da branch `main`. Os comandos do guia de `t/` pressupõem essa organização.

Uma forma de obter os arquivos é baixar os ZIPs das branches [main](https://github.com/fumiko0701/rathyon/archive/refs/heads/main.zip) e [utils](https://github.com/fumiko0701/rathyon/archive/refs/heads/utils.zip). Extraia os dois e copie da pasta `utils` para a raiz da pasta `main` as pastas que quiser usar, como `t/` e `tests/`.

Com Python 3.10 ou superior e o código da `main` junto com a pasta `tests/`, execute os testes a partir da raiz do projeto:

```powershell
python -m unittest discover -s tests
```
