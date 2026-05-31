---
marp: true
theme: gaia
_class: lead
paginate: true
backgroundColor: #1e1e1e
color: #f3f3f3
style: |
  section {
    font-family: 'Helvetica Neue', Arial, sans-serif;
    padding: 40px;
  }
  h1 {
    color: #4fc3f7;
  }
  h2 {
    color: #81c784;
    border-bottom: 2px solid #81c784;
  }
  code {
    background-color: #2d2d2d;
    color: #e57373;
  }
  footer {
    color: #888888;
  }
---

# Máquina de Turing Universal (MTU)
### Modelagem, Teoria e Simulação em Ruby

**Desenvolvido para a Disciplina de Teoria da Computação**

---

## 1. Introdução à MTU

*   **Conceito**: Proposta por Alan Turing em 1936, a MTU é uma máquina de Turing capaz de simular *qualquer outra* máquina de Turing $M$ a partir de sua codificação $C(M)$ e uma cadeia de entrada $w$.
*   **Linguagem da MTU**:
    $$ L = \{ C(M)\#w \mid w \in L(M) \} $$
*   **Significado Teórico**: É a base conceitual dos computadores modernos programáveis (onde dados e instruções residem na mesma fita).

---

## 2. Codificação Adotada (Encoding Acadêmico)

Para representar qualquer máquina $M$ na fita da MTU, definimos a seguinte notação clássica de símbolos:

*   **Estados não-finais (de rejeição/controle)**: `qa`, `qaa`, `qaaa`, ... (começam com `q` seguido por $k$ `a`s)
*   **Estados de aceitação**: `qb`, `qbb`, `qbbb`, ... (começam com `q` seguido por $k$ `b`s)
*   **Símbolos da fita**: `tc`, `tcc`, `tccc`, ... (começam com `t` seguido por $k$ `c`s)
*   **Símbolo branco (Blank)**: `B`
*   **Movimentos**: `r` (Direita / Right), `l` (Esquerda / Left)

---

## 3. Estrutura da Fita da MTU

A fita da Máquina Universal é dividida em duas grandes partes pelo delimitador `#`:

```
┌─────────────────┬───┬──────────────────┐
│ Transições C(M) │ # │ Cadeia de Entr.w │
└─────────────────┴───┴──────────────────┘
```

*   **Transições**: Concatenadas diretamente sem separadores. Exemplo de regra:
    $$ (q_{a}, t_{c}) \rightarrow (q_{aa}, t_{ccc}, R) \implies \text{qatcqaatcccr} $$
*   **Cadeia**: A fita original do usuário contendo os símbolos da cadeia $w$.

---

## 4. O Parser da MTU (Máquina de Turing em Ruby)

A classe `MTU` processa a fita de entrada simulando as transições de uma máquina real através de um laço principal e controle de estados:

*   **`:qi` a `:q_trans_done`**: Estados que realizam a leitura e o parsing do bloco de transições $C(M)$ sobre os novos termos (`q`, `t`, `B`, `r`, `l`).
*   **`:q_tape_read`**: Lê e valida a cadeia de entrada $w$ após o caractere `#`.
*   **`submaquina(transicoes)`**: A rotina que simula a execução passo a passo da máquina lida sobre a fita, gerenciando o cursor e o conteúdo.

---

## 5. Caso de Teste 1: Reconhecedor $a^n b^n$ (LLC)

*   **Linguagem**: Cadeias com número igual de $a$s e $b$s, com todos os $a$s antes dos $b$s ($n \geq 1$).
*   **Ideia de Modelagem**:
    1. Marca o primeiro `a` (`tc`) como `X` (`tccc`).
    2. Corre para a direita pulando `a`s e marcas de `b` até achar o primeiro `b` (`tcc`).
    3. Marca esse `b` como `Y` (`tcccc`) e volta à esquerda até o último `X`.
    4. Repete o ciclo. Ao final, valida se não restam `b`s órfãos.
*   **Codificação**:
    `qatcqaatcccr` + `qatccccqaaatccccr` + `qaBqbBr` + `qaatcqaatcr` ...

---

## 6. Caso de Teste 2: Reconhecedor $a^n b^n c^n$ (LSC)

*   **Linguagem**: Linguagem Sensível ao Contexto clássica (não livre de contexto).
*   **Ideia de Modelagem**:
    1. Marca o primeiro `a` (`tc`) com `X` (`tcccc`).
    2. Corre à direita pulando `a`s e `Y`s para achar o primeiro `b` (`tcc`), marcando-o como `Y` (`tccccc`).
    3. Continua à direita pulando `b`s e `Z`s para achar o primeiro `c` (`tccc`), marcando-o como `Z` (`tcccccc`).
    4. Volta para a esquerda até o último `X` e repete.
    5. No fim, valida que toda a fita foi marcada e aceita.

---

## 7. Caso de Teste 3: Multiplicação $a \times b$

*   **Problema**: Calcular $A \times B$ e gerar $A \cdot B$ símbolos de saída `c`.
*   **Ideia de Modelagem**:
    1. Para cada `a` (`tc`) na fita (marcado sequencialmente com `X` / `tcccc`):
    2. Varre todos os `b`s (`tcc`) marcando temporariamente com `Y` (`tccccc`).
    3. Para cada `b` marcado, corre até o final da fita e adiciona um `c` (`tccc`).
    4. Restaura os `Y`s de volta a `b` e repete para o próximo `a`.
    5. **Clean-up**: Ao fim, apaga todos os `X`s e `b`s da fita, deixando apenas a sequência resultante de `c`s (e brancos `B`).

---

## 8. Arquitetura de Código Ruby

*   `main.rb`: Runner principal que executa a suite de testes automotivos para cada caso (casos de aceitação e rejeição).
*   `maquina-turing-universal.rb`: Código-fonte da classe `MTU`. Implementa os estados do parser e o loop da máquina em fita virtual infinita.
*   `maquinas-teste.rb`: Biblioteca que define as tabelas de transição codificadas das três máquinas simuladas com o helper de tradução.

---

## 9. Resultados de Execução

Todos os casos de testes executados pela CLI passaram com sucesso:

1.  **$a^n b^n$**: Aceitou `"aabb"` e `"aaabbb"`, rejeitou `"abb"`.
2.  **$a^n b^n c^n$**: Aceitou `"abc"` e `"aabbcc"`, rejeitou `"abbc"`.
3.  **Multiplicação**:
    *   $3 \times 2 \implies$ fita resultante contém exatamente $6$ símbolos `tccc`.
    *   $2 \times 4 \implies$ fita resultante contém exatamente $8$ símbolos `tccc`.

---

## 10. Conclusão

*   A modelagem em MTU prova de forma prática a equivalência de Turing e a computabilidade de linguagens complexas (sensíveis ao contexto) e funções aritméticas usando regras puras de deslocamento e reescrita de fita.
*   A implementação em Ruby emulou com sucesso as transições de estados reais de forma legível e com alto poder de debug.

---
_Fim da Apresentação. Obrigado!_
