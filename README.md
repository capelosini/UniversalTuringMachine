# Máquina de Turing Universal (MTU) em Ruby

Este repositório contém uma implementação completa e funcional de uma **Máquina de Turing Universal (MTU)** escrita em Ruby. O simulador é capaz de analisar a codificação de uma máquina de Turing arbitrária $M$ a partir da própria fita e simular seu comportamento sobre uma cadeia de entrada $w$.

O projeto acompanha slides explicativos sobre a modelagem e funcionamento da máquina, além do runner automatizado CLI.

---

## 📋 Sumário
1. [Estrutura do Projeto](#-estrutura-do-projeto)
2. [Notação de Codificação (Encoding)](#-notação-de-codificação-encoding)
3. [Casos de Teste Inclusos](#-casos-de-teste-inclusos)
4. [Como Executar](#-como-executar)
5. [Modelagem e Teoria (Slides)](#-modelagem-e-teoria-slides)

---

## 📁 Estrutura do Projeto

Os arquivos principais deste repositório são:

*   **[maquina-turing-universal.rb](./maquina-turing-universal.rb)**: Contém a classe `MTU`. Implementa a máquina de estados do parser da fita virtual e o loop de simulação da sub-máquina.
*   **[maquinas-teste.rb](./maquinas-teste.rb)**: Encapsula as regras de transição codificadas e os utilitários de tradução das três máquinas de teste.
*   **[main.rb](./main.rb)**: Script runner de testes automatizados via CLI.
*   **[slides.md](./slides.md)**: Slides teóricos formatados para o ecossistema [Marp](https://marp.app/).

---

## ⚙️ Notação de Codificação (Encoding)

A fita da MTU possui o formato estrutural `C(M)#w`, onde `C(M)` representa as regras de transição de $M$, `#` é o divisor da fita, e `w` é a cadeia de entrada. As palavras-chave do alfabeto virtual adotadas para evitar ambiguidades no parsing são:

*   **Estados não-finais (Controle/Rejeição)**: `qa`, `qaa`, `qaaa`, ... (prefixo `q` seguido por um ou mais `a`s)
*   **Estados de aceitação**: `qb`, `qbb`, `qbbb`, ... (prefixo `q` seguido por um ou mais `b`s)
*   **Símbolos de fita**: `tc`, `tcc`, `tccc`, ... (prefixo `t` seguido por um ou mais `c`s)
*   **Símbolo branco (Blank)**: `B`
*   **Movimentação do cursor**: `r` (Direita / Right) e `l` (Esquerda / Left)

### Exemplo de Regra:
A transição matemática $(q_0, a) \rightarrow (q_1, X, D)$ é codificada como:
$$ (q_a, t_c) \rightarrow (q_{aa}, t_{ccc}, R) \implies \text{qatcqaatcccr} $$

---

## 🚀 Casos de Teste Inclusos

O simulador traz por padrão as codificações completas para três problemas clássicos da teoria da computação:

1.  **Linguagem Livre de Contexto $a^n b^n$**: Reconhece cadeias ordenadas com quantidade equivalente de $a$ e $b$ ($n \ge 1$).
    *   *Exemplos de Aceitação*: `"aabb"`, `"aaabbb"`
    *   *Exemplos de Rejeição*: `"abb"`, `"aabbb"`
2.  **Linguagem Sensível ao Contexto $a^n b^n c^n$**: Caso clássico não reconhecível por autômatos de pilha ordinários.
    *   *Exemplos de Aceitação*: `"abc"`, `"aabbcc"`
    *   *Exemplos de Rejeição*: `"abbc"`, `"abbcc"`
3.  **Multiplicação Aritmética $a \times b$**: Efetua $A \cdot B$ multiplicações unárias.
    *   *Exemplo*: $3 \times 2 = 6 \implies \text{input: } tc tc tc tcc tcc \text (aaabb) \rightarrow \text{output: } tccc tccc tccc tccc tccc tccc \text (cccccc)$
    *   *Clean-up*: Ao final, a fita é limpa de marcas e multiplicandos originais, deixando puramente a cadeia resultante.

---

## 🛠️ Como Executar

Para disparar os testes CLI automatizados que validam todas as três máquinas com inputs de sucesso e erro:

```bash
ruby main.rb
```

---

## 📊 Modelagem e Teoria (Slides)

Para visualizar os slides no formato Markdown do Marp, acesse o arquivo **[slides.md](./slides.md)**. 

> [!TIP]
> Você pode visualizar, apresentar e exportar os slides instantaneamente sem instalar nenhuma ferramenta local: basta copiar todo o conteúdo de [slides.md](./slides.md) e colá-lo no editor online [Marp Live (marp.live)](https://marp.live/).

O arquivo descreve:
*   A fundamentação matemática da MTU.
*   O mapeamento do alfabeto e símbolos virtuais.
*   Estruturas de dados internas e modelagem detalhada passo a passo de cada uma das três máquinas simuladas.