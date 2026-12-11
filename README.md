<p align="center">
  <img src="assets/rathyon_brand.svg" alt="Rathyon" width="240"/>
</p>

<h3 align="center">
  Linguagem de programação interpretada, simples e básica,<br/>
  com sintaxe em português e palavras-chave inspiradas nos<br/>
  movimentos e hábitos de um rato:
  <strong>roer</strong>, <strong>farejar</strong>, <strong>fujir</strong>,
  <strong>guinchar</strong>, <strong>escapar</strong>.
</h3>

<br/>

- **Extensão:** `.ra`
- **Versão da linguagem:** 0.2.3
- **Implementação:** Python (Scanner, Parser e Executor em módulos separados)
- **Plataforma do instalador:** Windows

---

## Conteúdo das branches

A branch `main` contém o interpretador. Os materiais auxiliares ficam em branches separadas e não aparecem ao clonar apenas a `main`:

- [Documentação](https://github.com/fumiko0701/rathyon/tree/docs/docs), na branch `docs`.
- [Exemplos, testes, instalador e extensão do VS Code](https://github.com/fumiko0701/rathyon/blob/utils/README.md), na branch `utils`.

Para executar os exemplos e testes de `utils`, use-os junto com o código da branch `main`, seguindo as instruções no README de `utils`.

<p align="center">
  <a href="https://github.com/fumiko0701/rathyon/releases/latest">
    <img src="https://img.shields.io/github/downloads/fumiko0701/rathyon/total?style=for-the-badge&labelColor=2c3e50&color=F29F05&logo=github&logoColor=white&label=Total%20Downloads" alt="Total Downloads">
  </a>
  <a href="https://github.com/fumiko0701/rathyon/releases/latest">
    <img src="https://img.shields.io/github/downloads/fumiko0701/rathyon/latest/total?style=for-the-badge&labelColor=2c3e50&color=BF4904&logo=github&logoColor=white&label=Latest%20Release" alt="Latest Release Downloads">
  </a>
</p>

<div align="center">
  <a href="https://deepwiki.com/fumiko0701/rathyon">
    <img src="https://img.shields.io/badge/DeepWiki-Documentação%20Oficial-2F6FEB?style=for-the-badge&logo=readthedocs&logoColor=white" alt="Documentação Oficial Rathyon"/>
  </a>
  <p>
    Consulte a documentação interativa da Rathyon,
    com explicações sobre sua arquitetura, funcionamento e estrutura.
  </p>
</div>

## Referência da linguagem

### Palavras-chave

| Rathyon     | Equivalente | Função                  |
| ----------- | ----------- | ----------------------- |
| `queijo`    | `int`       | Declara inteiro         |
| `migalha`   | `float`     | Declara decimal         |
| `barriga`   | `bool`      | Declara booleano        |
| `chiado`    | `str`       | Declara texto           |
| `ninho`     | `list`      | Declara lista           |
| `farejar`   | `if`        | Condicional             |
| `refarejar` | `elif`      | Condicional alternativa |
| `fujir`     | `else`      | Caso contrário          |
| `roer`      | `while`     | Laço de repetição       |
| `escapar`   | `break`     | Sai do laço             |
| `guinchar`  | `print`     | Imprime na saída        |
| `ouvir`     | `on`        | Declara uma rotina que responde a um evento |
| `sinalizar` | `emit`      | Dispara um evento       |
| `voltar`    | `return`    | Retorna da função       |
| `cheio`     | `true`      | Booleano verdadeiro     |
| `vazio`     | `false`     | Booleano falso          |
| `vasculhar` | `for`       | Laço sobre sequência    |
| `dentro`    | `in`        | Usado com o `for`       |
| `trilha`    | `range`     | Sequência de números    |
| `cavar`     | `def`       | Define uma função       |
| `procure`   | `import`    | Importa um módulo       |
| `seguir`    | `continue`  | Vai à próxima repetição |
| `cace`      | `switch`    | Seleciona um caso       |
| `presa`     | `case`      | Define uma alternativa  |

### Operadores

- **Aritméticos:** `+  -  *  /`
- **Comparação:** `==  !=  <  >  <=  >=`
- **Atribuição:** `=`
- **Strings:** use aspas duplas; escapes como `\n`, `\t`, `\\` e `\"` são aceitos.
- **Comentários em arquivos `.ra`:** `//` descarta o restante da linha, inclusive um `;` depois dele. Entre aspas, `//` faz parte do texto.

### Regiões

As regiões organizam blocos do programa e permitem saltar para uma região pelo nome:

- `#tunel nome` — inicia uma região.
- `#toca` — encerra a região atual.
- `#vaparatunel nome` — salta para a região indicada.

As regiões `entrada` e `saida` são executadas no início e no fim do programa. `passagem` identifica uma região comum e recebe destaque no VS Code.

---
### Regras e limitações

- Declarações, atribuições e chamadas terminam com `;`; blocos usam `{}`.
- Atribuir um valor cria a variável, mesmo sem declaração prévia.
- Na declaração, `queijo` converte o valor para inteiro e `migalha` para decimal. Nas reatribuições, o tipo da variável não é verificado.
- `barriga`, `chiado` e `ninho` declaram booleanos, textos e listas. Listas usam `[]`, aceitam acesso por índice e podem ser percorridas com `vasculhar`.
- Parâmetros de funções podem receber tipo: `cavar somar(queijo a, queijo b) { voltar a + b; }`. O tipo antes do nome da função indica o retorno. Só os parâmetros anotados têm o tipo verificado.
- `procure math;` importa um módulo Python; seus membros podem ser chamados com ponto, como `math.sqrt(4)`.
- `cace valor { presa 1 { ... } fujir { ... } }` executa o primeiro caso correspondente; `fujir` é opcional e funciona como padrão.
- Para ler do teclado em um arquivo `.ra`, importe `builtins` com `procure builtins;` e use `nome = builtins.input();`.

---

## Instalação e setup

### Requisitos

- Windows 10 ou superior
- Para usar o instalador, não é necessário instalar Python.

### Opção 1 — Instalador gráfico (recomendado)

1. Abra a [versão mais recente](https://github.com/fumiko0701/rathyon/releases/latest) e baixe `rathyon_setup.exe` em **Assets**.
2. Execute o instalador com acesso à internet. Marque **Adicionar ao PATH do Windows** para usar o comando `rathyon` de qualquer pasta. A associação de arquivos `.ra` é opcional.
3. No Bloco de Notas, salve o exemplo como `meu_programa.ra`, escolhendo **Todos os arquivos**.

   ```rathyon
   queijo idade = 18;
   guinchar(idade);
   ```

4. Abra a pasta do arquivo no Explorador, digite `powershell` na barra de endereço e pressione Enter. Execute `rathyon .\meu_programa.ra`. A saída esperada é `18`.

Se o terminal ainda não encontrar `rathyon`, use o caminho da instalação. Para a pasta padrão, execute

```powershell
& "$env:LOCALAPPDATA\Programs\Rathyon\rathyon.exe" .\meu_programa.ra
```

Se baixou apenas `rathyon_v0.2.3.exe`, coloque-o junto de `meu_programa.ra` e execute `.\rathyon_v0.2.3.exe .\meu_programa.ra`.

Com a mesma versão do motor já instalada, o assistente encerra antes da seleção de componentes. Para acrescentar o PATH manualmente, use a pasta que contém `rathyon.exe`. A instalação separada da extensão está no [README de `utils`](https://github.com/fumiko0701/rathyon/blob/utils/README.md).

### Opção 2 — Executar a partir do código-fonte

Com Python 3.10 ou superior instalado, crie `meu_programa.ra` na raiz do projeto:

```rathyon
queijo idade = 18;
guinchar(idade);
```

Execute o arquivo:

```powershell
python rathyon.py meu_programa.ra
```

### Opção 3 — Build via `config/build.py` (Desenvolvedores)

Para gerar o executável, abra o PowerShell na raiz do projeto e execute:

```powershell
python -m pip install -r requirements.txt
python config/build.py
```

No Windows, o executável será criado em `dist/rathyon.exe`. Para executá-lo da raiz do projeto, use `.\dist\rathyon.exe meu_programa.ra`.

#### Configurando o PATH (apenas Windows)

Para poder rodar `rathyon arquivo.ra` de qualquer pasta no seu terminal (sem precisar digitar o caminho completo do `.exe`):

1. Copie o caminho completo da pasta `dist` (ex: `C:\Users\SeuUsuario\Documents\rathyon\dist`).
2. Pesquise no menu Iniciar por **"Editar as variáveis de ambiente do sistema"**.
3. Clique em **Variáveis de Ambiente** → encontre a variável **Path** e clique em **Editar**.
4. Clique em **Novo**, cole o caminho copiado e dê **OK** em tudo.

> **Importante:** feche e abra um novo terminal para que as alterações tenham efeito.

### Uso da CLI

```bash
python rathyon.py meu_programa.ra   # executa pelo código-fonte
rathyon meu_programa.ra             # executa o .exe se dist estiver no PATH
```

Sem arquivo, `rathyon` abre o console interativo, que traduz algumas palavras para Python. Nele, `input()` lê do teclado e `guinchar(7 // 2)` imprime `3`. Nos arquivos `.ra`, o Scanner trata `//` como comentário.

As opções `--help`, `--version` e `--info` não estão disponíveis nesta versão.

---

## Estrutura do projeto

```text
RATHYON/
├── assets/                     # Ícones e identidade visual
├── config/
│   ├── build.py                # Script de build
│   └── palavras_reservadas.json
├── src/                        # Scanner, Parser, Executor e autômatos
├── rathyon.py                  # CLI e ponto de entrada
├── requirements.txt            # Dependências do build
└── README.md
```

Exemplos, testes, documentação e extensão do VS Code ficam nas branches indicadas acima.

---

## Tecnologias

| Tecnologia      | Uso                                                              |
|-----------------|------------------------------------------------------------|
| **Python 3**    | Scanner, Parser, Executor e CLI                                  |
| **JavaScript**  | Extensão de suporte para o VS Code                               |
| **PyInstaller** | Gera `rathyon.exe` a partir do código-fonte                      |

### Arquitetura do interpretador

```text
arquivo .ra → Scanner (tokens) → Parser (AST) → Executor
```

1. **Scanner** (`src/lexer.py`): converte o texto em tokens com linha e coluna.
2. **Parser** (`src/parser.py`): analisa os tokens e gera a árvore do programa.
3. **Executor** (`src/executor.py`): percorre a árvore e executa as instruções.

Falhas léxicas e sintáticas começam com `Erro de sintaxe/lexico em` e indicam a posição no arquivo. Falhas durante a execução começam com `Erro ao executar`.

---

## Integrantes

| Aluno                             | Matrícula |
| --------------------------------- | --------- |
| Pedro Artur Rolemberg Ferreira Nogueira | 01705061  |
| Marcos Emanuel Celestino Tavares  | 01718690  |
| Jhonas Xavier dos Santos Silva    | 01694333  |
| Alessandra Júlia Santos Mendonça  | 01710330  |
| Guilherme de Oliveira Lopes Silva | 01699872  |
| Alfred Manoel Vincente Silva da Rocha | 01695802  |
| Alan Sergio Rodrigues de Carvalho | 01697157  |

---
**_"Rathyon é um projeto sem fim lucrativos feito por universitários cansados para o mundo."_**
