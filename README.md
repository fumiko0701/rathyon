# Materiais auxiliares do Rathyon

Esta branch reúne arquivos usados junto com o interpretador, que está na branch [main](https://github.com/fumiko0701/rathyon/tree/main).

## O que há nesta branch

- `t/`: programas `.ra` para testar manualmente. O guia está em [t/README_TESTES.md](t/README_TESTES.md).
- `tests/`: testes automatizados em Python.
- `bench/`: benchmark do Scanner e do Executor.
- `RathyonInstaller/`: arquivos do instalador para Windows.
- `vscode_rathyon_vX.Y.Z/`: extensão do VS Code.

Esta branch não contém `rathyon.py` nem `src/`. Para executar os programas e testes, coloque as pastas `t/` e/ou `tests/` na raiz de uma cópia da branch `main`. Os comandos do guia de `t/` pressupõem essa organização.

Uma forma de obter os arquivos é baixar os ZIPs das branches [main](https://github.com/fumiko0701/rathyon/archive/refs/heads/main.zip) e [utils](https://github.com/fumiko0701/rathyon/archive/refs/heads/utils.zip). Extraia os dois e copie da pasta `utils` para a raiz da pasta `main` as pastas que quiser usar, como `t/` e `tests/`.

Com Python 3.10 ou superior e o código da `main` junto com a pasta `tests/`, execute os testes a partir da raiz do projeto:

```powershell
python -m unittest discover -s tests
```

Para reproduzir o benchmark, copie também `bench/` para a raiz da `main` e execute `python bench/benchmark.py`. O JSON com os tempos mínimo, médio e máximo fica em `bench/resultados/`. No Scanner, cada bloco tem três linhas. No Executor, uma expressão com 100 termos tem 99 somas, e `nos` conta as instruções do corpo principal. Para gerar os gráficos, instale antes as dependências com `python -m pip install -r bench/requirements.txt`.

### Extensão do VS Code

Com o VS Code 1.74 ou superior da série 1.x, extraia o ZIP da extensão, execute `instalar-extensao.bat` na pasta que contém `package.json` e reabra o editor. O setup do Rathyon só oferece a extensão se encontrar o ZIP na release e a pasta `%USERPROFILE%\.vscode\extensions` no computador.

O tema do editor define as cores das palavras. A extensão grava a paleta de tokens na configuração do tema `rathyon`. O destaque das regiões é aplicado separadamente. Ao desinstalar, podem permanecer pastas de versões anteriores da extensão e as regras de cor nas configurações do VS Code.
