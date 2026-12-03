# Analisador Léxico (Scanner) — Linguagem do Rato

**Centro Universitário Maurício de Nassau**
**Curso de Ciência da Computação**
**Maceió — AL, 2026**

## Integrantes

- Alessandra Júlia Santos Mendonça — 01710330
- Jhonas Xavier dos Santos Silva — 01694333
- Marcos Emanuel Celestino Tavares — 01718690
- Guilherme de Oliveira Lopes Silva — 01699872
- Alan Sergio Rodrigues de Carvalho — 01697157
- Alfred Manoel Vincente Silva da Rocha — 01695802
- Pedro Artur Rolemberg Ferreira Nogueira — 01705061

## Sumário

1. [Introdução](#1-introdução)
2. [Objetivos](#2-objetivos)
3. [Fundamentação teórica](#3-fundamentação-teórica)
4. [Metodologia](#4-metodologia)
5. [Desenvolvimento do Scanner](#5-desenvolvimento-do-scanner)
6. [Diagramas dos autômatos](#6-diagramas-dos-autômatos)
7. [Testes e resultados](#7-testes-e-resultados)
8. [Conclusão](#8-conclusão)
9. [Referências](#9-referências)

## 1. Introdução

O desenvolvimento de uma mini-linguagem de programação envolve a definição de uma estrutura própria para representar comandos e de regras para escrever e interpretar as instruções. Este projeto propõe uma mini-linguagem fundamentada no paradigma de programação orientada a eventos, cuja sintaxe e semântica são inspiradas em comportamentos e ações associados aos ratos.

A proposta usa elementos temáticos relacionados a esses animais como referência para organizar eventos e ações, dando identidade própria à linguagem e uma abordagem diferenciada para aplicar conceitos de linguagens formais.

O relatório apresenta os conceitos e as regras do analisador léxico (Scanner), responsável por percorrer o código-fonte e classificar seus elementos em categorias chamadas tokens. A especificação formal registra as regras léxicas da linguagem e o estado das decisões relacionadas à sua evolução.

Na execução de arquivos `.ra`, o programa usa Scanner, Parser e Executor. O console interativo segue um caminho separado e traduz algumas palavras para Python. O relatório aborda linguagens formais, expressões regulares e autômatos usados no Scanner.

## 2. Objetivos

Desenvolver e documentar a especificação de um analisador léxico (Scanner) para uma linguagem de programação temática, utilizando linguagens formais, expressões regulares e autômatos finitos determinísticos para reconhecer e classificar os elementos léxicos.

### 2.1 Objetivo geral

- Definir o alfabeto e as categorias de tokens da linguagem;
- Estabelecer expressões regulares para representar os padrões léxicos;
- Modelar autômatos finitos determinísticos para o reconhecimento de identificadores, números e operadores;
- Descrever o processo de identificação e classificação dos lexemas;
- Aplicar a estratégia de maior casamento (*maximal munch*) durante o reconhecimento dos tokens;
- Especificar mecanismos para identificação e tratamento de erros léxicos;
- Documentar as simulações da proposta de Scanner.

### 2.2 Objetivos específicos

- Definir as categorias de tokens da linguagem;
- Representar os padrões com expressões regulares e autômatos;
- Descrever o tratamento de erros léxicos.

## 3. Fundamentação teórica

### 3.1 Compiladores e análise léxica

Um compilador é um programa responsável por traduzir um código escrito em uma linguagem de programação para outra representação, geralmente uma linguagem de máquina ou uma forma intermediária. Esse processo é dividido em etapas, que analisam diferentes aspectos do código-fonte.

A análise léxica é uma das primeiras etapas desse processo. Sua responsabilidade é percorrer o código-fonte, identificar sequências de caracteres que formam unidades significativas e classificá-las em categorias denominadas tokens.

O componente responsável por essa atividade é chamado de analisador léxico ou Scanner. Além de reconhecer os elementos válidos da linguagem, ele também pode identificar caracteres inválidos e informar a ocorrência de erros léxicos.

### 3.2 Tokens e lexemas

Token é a classificação atribuída a uma unidade reconhecida durante a análise léxica. Já o lexema corresponde à sequência de caracteres presentes no código-fonte que representa determinado token.

Considere a declaração abaixo.

```rathyon
queijo idade = 18;
```

O Scanner separa `queijo` (palavra reservada), `idade` (identificador), `=` (atribuição), `18` (inteiro) e `;` (delimitador).

### 3.3 Expressões regulares

Expressões regulares são representações formais utilizadas para descrever padrões de cadeias de caracteres. Elas permitem definir quais sequências pertencem a determinadas linguagens regulares.

No desenvolvimento do Scanner, as expressões regulares são utilizadas para especificar os padrões de reconhecimento dos tokens, como identificadores, números inteiros, números decimais e operadores.

### 3.4 Autômatos finitos

Autômatos finitos são modelos matemáticos utilizados para reconhecer linguagens regulares. Um autômato finito determinístico é definido por um conjunto de estados, um alfabeto, uma função de transição, um estado inicial e um conjunto de estados finais.

## 4. Metodologia

Foram reunidas as palavras e os símbolos previstos para a linguagem. Depois, foram definidos padrões para os tokens e implementados reconhecedores por meio de autômatos. Os testes do projeto verificam o Scanner, o Parser e casos de integração.

## 5. Desenvolvimento do Scanner

### 5.1 Especificação da linguagem e categorias de tokens

A proposta considera palavras reservadas, identificadores, números inteiros e decimais, strings entre aspas duplas, operadores e delimitadores. Colchetes são delimitadores usados em listas.

A linguagem também permite comentários de linha iniciados por `//`. O Scanner ignora todo o conteúdo após esse marcador até o final da linha, sem consumir a quebra de linha, que continua sendo processada normalmente como separador.

A lista completa e as decisões ainda pendentes estão em [SPECIFICATIONS.md](SPECIFICATIONS.md).

### 5.2 Modelagem matemática e expressões regulares

Os padrões e as tabelas dos autômatos estão descritos em [REGULAR_EXPRESSIONS.md](REGULAR_EXPRESSIONS.md) e [AUTOMATA.md](AUTOMATA.md). Por exemplo, um identificador segue o padrão `(L|_)(L|D|_)*`, em que `L` representa uma letra e `D`, um dígito.

### 5.3 Implementação e funcionamento do Scanner

O Scanner implementado em `src/lexer.py` reconhece tokens e registra suas posições no código. Strings são reconhecidas por uma regra própria, com aspas duplas e escapes definidos na especificação.

Os comentários de linha iniciados por `//` são ignorados durante a leitura, sem gerar tokens. A quebra de linha não é consumida pelo mecanismo de reconhecimento dos comentários, permitindo que o Scanner continue processando normalmente os separadores.

O Scanner também reconhece as diretivas `#tunel`, `#toca` e `#vaparatunel` por uma regra específica. Essas diretivas são utilizadas para organizar regiões do programa e realizar saltos entre elas.

O Parser, em `src/parser.py`, utiliza os tokens produzidos pelo Scanner para montar a árvore sintática do programa. O Executor, em `src/executor.py`, percorre essa árvore e executa as instruções.

### 5.4 Refatoração do Scanner e do Executor

Durante a evolução do projeto, foram realizadas refatorações nos módulos do Scanner e do Executor, com o objetivo de reduzir a repetição de código, melhorar a organização interna e otimizar o processamento dos programas.

#### Refatoração do Scanner

No Scanner, foi implementada uma tabela fixa de classes de caracteres, responsável por classificar os símbolos da entrada e facilitar o direcionamento para os reconhecedores correspondentes.

Também foi desenvolvido um reconhecedor genérico, denominado `_simples`, para processar construções de reconhecimento semelhantes, permitindo reutilizar a lógica de identificação de diferentes categorias de tokens.

Além disso, o despacho dos reconhecedores passou a ser realizado com base na classe do caractere atual. Essa abordagem reduziu a repetição de estruturas condicionais e tornou o processo de reconhecimento léxico mais organizado.

#### Refatoração do Executor

No Executor, o despacho dos nós e das expressões da árvore sintática passou a utilizar a função `getattr`, permitindo localizar dinamicamente os métodos responsáveis pelo processamento de cada tipo de construção.

Também foi adotado um mapa de operadores, evitando a criação de funções lambda a cada avaliação de expressão e centralizando a associação entre operadores e suas respectivas operações.

A lógica de gerenciamento de regiões e da diretiva `#vaparatunel` foi unificada, reduzindo a duplicação de código responsável pelo controle dos saltos entre regiões.

Por fim, o gerenciamento de escopos de funções e eventos passou a utilizar um único mecanismo, padronizando o controle do contexto de execução.

O benchmark registra os tempos da versão testada para diferentes tamanhos de entrada. Uma comparação de desempenho entre versões exige repetir o teste nas mesmas condições.

### 5.5 Tratamento de erros léxicos

Quando encontra caracteres fora do alfabeto definido, o Scanner registra erros com linha e coluna e continua a leitura. Ao analisar um arquivo, o Parser interrompe a execução se houver erro léxico ou sintático.

## 6. Diagramas dos autômatos

q₀ é o estado inicial. `L` representa uma letra e `D`, um dígito. As tabelas completas, incluindo as de diretivas e comentários, estão em [AUTOMATA.md](AUTOMATA.md).

### 6.1 AFD de identificadores

```mermaid
flowchart LR
    q0((q₀)) -->|"L ou _"| q1(((q₁)))
    q1 -->|"L, D ou _"| q1
```

Em `rato1`, `r` leva de q₀ a q₁. As demais letras e o dígito mantêm o AFD em q₁, estado final. O Scanner consulta a lista de palavras reservadas e classifica `rato1` como identificador.

### 6.2 AFD de números

```mermaid
flowchart LR
    q0((q₀)) -->|D| q1(((q₁)))
    q1 -->|D| q1
    q1 -->|"."| q2((q₂))
    q2 -->|D| q3(((q₃)))
    q3 -->|D| q3
```

`3` termina em q₁ (inteiro). Em `3.14`, o ponto leva a q₂, `1` leva a q₃ e `4` mantém q₃ (decimal). Em `5.`, o último estado final é q₁. O Scanner emite `5` e aponta erro no ponto.

### 6.3 AFD de operadores relacionais e atribuição

| Primeiro sinal | Estado alcançado | Se vier `=` em seguida |
| --- | --- | --- |
| `=` | q₁ aceita atribuição | q₂ aceita `==` |
| `!` | q₃ aguarda `=` | q₄ aceita `!=` |
| `<` | q₅ aceita `<` | q₆ aceita `<=` |
| `>` | q₇ aceita `>` | q₈ aceita `>=` |

Em `>=`, o AFD passa de q₀ a q₇ e depois a q₈. O Scanner emite um único operador de comparação.

### 6.4 AFDs de operadores aritméticos e delimitadores

| AFD | Símbolos que levam de q₀ ao estado final qf |
| --- | --- |
| Aritméticos | `+` `-` `*` `/` |
| Delimitadores | `(` `)` `{` `}` `[` `]` `;` `,` `.` |

Em `a / b;`, `/` é um operador e `;` é um delimitador. `//` abre comentário. O ponto é delimitador antes de letra ou `_`, como em `math.sqrt`.

## 7. Testes e resultados

Com Python 3.10 ou superior, copie `tests/` e `t/` da [branch `utils`](https://github.com/fumiko0701/rathyon/tree/utils) para a raiz da `main`, ao lado de `rathyon.py`. Nessa pasta, execute

```powershell
python -m unittest discover -s tests
python rathyon.py t/teste_comentarios.ra
```

O segundo comando imprime `10`, `5.0` e `Isso // faz parte do texto`, em linhas separadas. Na versão 0.2.3, os 39 testes automatizados passaram. Dos 22 programas da pasta `t/`, 15 terminaram normalmente e sete produziram os erros previstos no [guia de testes](https://github.com/fumiko0701/rathyon/blob/utils/t/README_TESTES.md).

## 8. Conclusão

O trabalho apresenta as regras léxicas e os autômatos do Rathyon. No programa atual, o Scanner, o Parser e o Executor formam o caminho usado para executar arquivos `.ra`. A especificação léxica continua em rascunho enquanto algumas decisões aguardam validação do grupo.

## 9. Referências

- Projeto Rathyon. Código-fonte: `src/lexer.py`, `src/parser.py`, `src/executor.py` e `src/automata.py`.
- Projeto Rathyon. Testes automatizados: `tests/`.
- Projeto Rathyon. [Especificação léxica](SPECIFICATIONS.md).
- Projeto Rathyon. [Autômatos](AUTOMATA.md).
- Projeto Rathyon. [Expressões regulares](REGULAR_EXPRESSIONS.md).
- Projeto Rathyon. [Gramática](grammar.md).
