# T02 — Formalizar expressões regulares

## 1. Objetivo

Documentar os padrões de identificadores, inteiros, decimais, operadores, delimitadores e palavras reservadas da Linguagem do Rato, explicando a prioridade de classificação de KEYWORD sobre IDENTIFIER.

Este documento registra os padrões atuais do Scanner e mantém separados os reconhecedores por AFD e o reconhecimento especial de strings.

## 2. Notação

Sejam:

- `letra = a|b|…|z|A|B|…|Z`
- `digito = 0|1|…|9`
- `HEX`: dígito de `0` a `9` ou letra de `a` a `f` ou de `A` a `F`.

Convenções:

| Notação | Significado |
|---|---|
| `a\|b` | União: a ou b |
| `ab` | Concatenação |
| `a*` | Fecho de Kleene: zero ou mais repetições |
| `a+` | Uma ou mais repetições, equivalente a `aa*` |

Nas expressões abaixo, os caracteres dos operadores e delimitadores representam os símbolos literais da linguagem. O ponto de FLOAT representa o caractere `.`. O ponto de DELIMITER só vale quando o caractere seguinte é letra ou `_`.

## 3. Expressões regulares

As expressões abaixo descrevem os padrões reconhecidos pelo Scanner atual.

```text
IDENTIFIER = (letra | _)(letra | digito | _)*

INTEGER = digito digito*

FLOAT = digito+ . digito+

ARITHMETIC = + | - | * | /

RELATIONAL = == | != | >= | <= | > | <

ASSIGNMENT = =

DELIMITER = ( | ) | { | } | [ | ] | ; | , | .   (o ponto só se o próximo caractere for letra ou _)

STRING = aspas_duplas (caractere a partir de U+0020, exceto aspas e barra_invertida | escape_JSON)* aspas_duplas

escape_JSON = \\ ( \" | \\ | / | b | f | n | r | t | u HEX HEX HEX HEX )

KEYWORD = farejar | refarejar | fujir | roer | queijo | migalha
          | guinchar | ouvir | sinalizar | voltar | escapar | cheio
          | vazio | vasculhar | dentro | trilha | cavar | barriga
          | chiado | ninho | seguir | cace | presa | procure
```

**Diretivas de região.** Não pertencem às categorias acima. Sejam `ESP = (espaço | tab)` e `RESTO = (qualquer caractere exceto \n)*`:

```
DIR_TUNEL = #tunel  ESP*  (letra | digito | _)+  RESTO
DIR_GOTO  = #vaparatunel  ESP*  (letra | digito | _)+  RESTO
DIR_TOCA  = #toca  RESTO
```

Condição: a palavra depois do `#` é a maior sequência de `(letra | _)`, e ela deve ser exatamente `tunel`, `vaparatunel` ou `toca`. Por isso `#tocaX` é erro e `#toca1` é aceito. AFDs e simulações em [AUTOMATA.md](AUTOMATA.md#45-diretivas-de-região); decisões D03 e D04 em [SPECIFICATIONS.md](SPECIFICATIONS.md).

**Comentário de linha.** Não gera token: o Scanner o descarta. Com `RESTO = (qualquer caractere exceto \n)*`:

```
COMENTARIO = // RESTO
```

Condições: o `//` só inicia comentário fora de string, e o `\n` não faz parte do comentário. Como `//` é um casamento mais longo que `/`, ele tem prioridade sobre ARITHMETIC (`/` sozinho). AFD e simulações em [AUTOMATA.md](AUTOMATA.md#46-comentários-de-linha);

Na tabela de categorias da especificação, ARITHMETIC corresponde a ARITHMETIC_OPERATOR e RELATIONAL corresponde a RELATIONAL_OPERATOR. As expressões acima preservam os nomes utilizados na seção original.

## 4. Descrição dos padrões

### 4.1 IDENTIFIER

Começa com uma letra sem acento ou sublinhado (`_`). Os caracteres seguintes podem ser letras sem acento, dígitos ou sublinhados.

### 4.2 INTEGER

Contém um ou mais dígitos, sem sinal. Zeros à esquerda são aceitos.

O sinal `-` é um operador separado: `-5` produz ARITHMETIC_OPERATOR `-` e INTEGER `5`.

### 4.3 FLOAT

Contém um ou mais dígitos antes do ponto e um ou mais dígitos depois dele. As duas partes são obrigatórias.

### 4.4 ARITHMETIC

Reconhece um dos operadores aritméticos: `+`, `-`, `*` ou `/`.

### 4.5 RELATIONAL

Reconhece um dos operadores relacionais: `==`, `!=`, `>=`, `<=`, `>` ou `<`.

O caractere `!` isolado não é aceito.

### 4.6 ASSIGNMENT

Reconhece o símbolo de atribuição `=`.

### 4.7 DELIMITER

Reconhece um dos delimitadores: `(`, `)`, `{`, `}`, `[`, `]`, `;`, `,` ou `.` quando o caractere seguinte é letra ou `_` (acesso a módulo, como `math.sqrt`). Se o ponto inicia um token, `.14` gera erro no ponto. Entre dígitos, como em `3.14`, ele faz parte do decimal.

### 4.8 KEYWORD

Reconhece exatamente uma das 24 palavras reservadas:

| Palavra reservada |
|---|
| farejar |
| refarejar |
| fujir |
| roer |
| queijo |
| migalha |
| guinchar |
| ouvir |
| sinalizar |
| voltar |
| escapar |
| cheio |
| vazio |
| barriga |
| chiado |
| ninho |
| vasculhar |
| dentro |
| trilha |
| cavar |
| procure |
| seguir |
| cace |
| presa |

`cheio` e `vazio` são valores booleanos; `barriga` é o tipo Boolean. `vasculhar`, `dentro`, `trilha` e `cavar` integram oficialmente o conjunto K, conforme a decisão D02.

## 5. Prioridade de KEYWORD sobre IDENTIFIER

Todo elemento de K também pertence a L(IDENTIFIER):

```text
K ⊂ L(IDENTIFIER)
```

O scanner reconhece primeiro a palavra completa pelo AFD de identificador e, depois, consulta o conjunto K:

```text
se lexema ∈ K → KEYWORD
senão        → IDENTIFIER
```

A linguagem é case-sensitive: as palavras reservadas são escritas em letras minúsculas.

| Lexema | Classificação | Justificativa |
|---|---|---|
| `farejar` | KEYWORD | Pertence a K |
| `refarejar` | KEYWORD | A palavra completa pertence a K |
| `farejares` | IDENTIFIER | Corresponde ao padrão de identificador, mas não pertence a K |
| `Farejar` | IDENTIFIER | A capitalização é diferente da palavra reservada |
| `_rato1` | IDENTIFIER | Corresponde ao padrão de identificador e não pertence a K |

O reconhecimento utiliza maximal munch: o scanner devolve o maior prefixo aceito. Assim, `refarejar` é reconhecido inteiro, e `farejares` não é dividido em uma palavra reservada e um sufixo.

## 6. Exemplos aceitos e rejeitados

Nesta tabela, “rejeitado” significa que a entrada inteira não corresponde ao padrão indicado. Isso não significa necessariamente que todos os seus caracteres geram erro: o scanner pode reconhecer tokens separados.

| Padrão | Exemplos aceitos | Exemplos rejeitados como um único lexema desse padrão |
|---|---|---|
| IDENTIFIER | `rato`, `_rato1`, `nota1`, `Farejar` | `1rato`, `rato@`, `3.14` |
| INTEGER | `0`, `5`, `007`, `123` | `-5`, `3.14`, `123abc` |
| FLOAT | `3.14`, `10.5`, `0.0` | `5.`, `.5`, `9.8.7`, `5` |
| ARITHMETIC | `+`, `-`, `*`, `/` | `=`, `>=`, `++` |
| RELATIONAL | `==`, `!=`, `>=`, `<=`, `>`, `<` | `!`, `=`, `=<` |
| ASSIGNMENT | `=` | `==`, `!=`, `=<` |
| DELIMITER | `(`, `)`, `{`, `}`, `[`, `]`, `;`, `,`, `.` (antes de letra, como em `a.b`) | `.` seguido de dígito ou espaço (`.5`), `_`, `()` |
| KEYWORD | `farejar`, `refarejar`, `cheio`, `vazio`, `barriga`, `chiado`, `ninho`, `seguir`, `cace`, `presa` | `Farejar`, `farejares`, `_rato1` |

Embora `farejar` corresponda à expressão de IDENTIFIER, sua classificação final é KEYWORD devido à consulta ao conjunto K.

## 7. Casos de decisão do scanner

Os resultados abaixo seguem as regras da especificação original.

| Entrada | Resultado esperado |
|---|---|
| `farejar` | KEYWORD |
| `refarejar` | KEYWORD, em um único token |
| `farejares` | IDENTIFIER |
| `Farejar` | IDENTIFIER |
| `_rato1` | IDENTIFIER |
| `007` | INTEGER |
| `3.14` | FLOAT |
| `-5` | ARITHMETIC_OPERATOR `-` e INTEGER `5` |
| `123abc` | Um único erro léxico de número malformado, consumindo toda a sequência |
| `5.` | INTEGER `5` e erro no ponto |
| `.5` | Erro no ponto e INTEGER `5` |
| `9.8.7` | FLOAT `9.8`, erro no segundo ponto e INTEGER `7` |
| `5.abc` | INTEGER `5`, DELIMITER `.` e IDENTIFIER `abc`, sem erro |
| `math.sqrt` | IDENTIFIER `math`, DELIMITER `.` e IDENTIFIER `sqrt` |
| `x.5` | IDENTIFIER `x`, erro no ponto e INTEGER `5` |
| `"ola"` | STRING |
| `"abc` | Erro de string sem fechamento, consumindo até o fim da linha |
| `"a\qb"` | Erro de escape inválido, consumindo a string inteira |
| `>=` | RELATIONAL_OPERATOR, em um único token |
| `=<` | ASSIGNMENT `=` e RELATIONAL_OPERATOR `<` |
| `!` | Erro léxico |
| `x!=y` | IDENTIFIER `x`, RELATIONAL_OPERATOR `!=` e IDENTIFIER `y` |
| `@` | Erro léxico |
| `cheio` | KEYWORD |
| `vasculhar` | KEYWORD |
| `dentro1` | IDENTIFIER (a palavra inteira não pertence a K) |
| `// oi` | Nenhum token (comentário descartado) |
| `x = 4 // 2;` | IDENTIFIER, ASSIGNMENT, INTEGER `4`; o comentário descarta `// 2;` |
| `a / b` | IDENTIFIER, ARITHMETIC_OPERATOR, IDENTIFIER |
| `a / / b` | IDENTIFIER, dois ARITHMETIC_OPERATOR e IDENTIFIER |

Espaço, tabulação e quebra de linha são ignorados e funcionam como separadores. Comentários de linha iniciados por `//` são descartados (seção 3).

## 8. Critérios de conclusão da T02

- Expressões regulares documentadas para todas as categorias previstas.
- Notação das expressões explicada.
- Prioridade de KEYWORD sobre IDENTIFIER explicada.
- Exemplos aceitos e rejeitados apresentados para cada padrão.
- Padrões conferidos com a proposta da T01; a aprovação do grupo continua pendente.
- Seção correspondente integrada ao relatório em LaTeX.

Este arquivo constitui o entregável Markdown da T02. A aprovação da especificação na T01 e a integração ao relatório LaTeX devem ser verificadas pelo grupo.

## 9. Referências

- Especificação Léxica da Linguagem do Rato, versão 1.0 — seções 1, 2, 3, 6 e 7. As regras consultáveis no repositório estão em [SPECIFICATIONS.md](SPECIFICATIONS.md).
- Escopo do Projeto Linguagem do Rato — tarefa T02, material de referência do grupo.