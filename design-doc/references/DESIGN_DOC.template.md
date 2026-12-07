<!--
Template de Design Doc. A skill `/design-doc` copia este arquivo para `.docs/design/<assunto>.md`.
Estrutura baseada no modelo "Design Doc: Adoção de Arquitetura de Microsserviços".
Diagramas são escritos em Mermaid, nunca em ASCII. Remova as instruções em itálico e os exemplos ao
escrever a versão final.
-->

# Design Doc: <título da decisão>

> **Status:** Rascunho
> **Autor:** <nome>
> **Data:** AAAA-MM-DD
> **Revisores:** <nomes>
> **Decisão proposta:** <uma frase com a arquitetura/abordagem escolhida>

## 1. Contexto e Problema

*Descreva o sistema como ele é hoje e o que motivou este documento. Termine com a proposta
em uma frase, como no modelo: "Para resolver esses problemas, estamos propondo…".*

<contexto atual: stack, tamanho do sistema, time, restrições>

Isso tem gerado desafios como:

- **<dor 1>:** <impacto no produto ou no time>
- **<dor 2>:** <impacto>
- **<dor 3>:** <impacto>

Para resolver esses problemas, estamos propondo <proposta em uma frase>.

## 2. Objetivos

*O que o resultado precisa entregar. Prefira objetivos verificáveis; separe o que está fora de escopo.*

- <objetivo 1>
- <objetivo 2>
- <objetivo 3>
- <objetivo 4>

**Fora de escopo:** <o que este documento não decide>

## 3. Arquitetura Proposta

### 3.1. Divisão dos serviços / componentes

*Cada serviço ou componente com uma responsabilidade única e explícita.*

| Componente | Responsabilidade | Tecnologia |
|---|---|---|
| <Serviço A> | <o que ele faz> | <stack> |
| <Serviço B> | <o que ele faz> | <stack> |
| <Serviço C> | <o que ele faz> | <stack> |

### 3.2. Comunicação

*Como as partes conversam: eventos assíncronos, REST, filas, contratos. Diga o que é síncrono e o
que é assíncrono, e por quê.*

- **Assíncrono:** <ex.: eventos via Kafka; reduz acoplamento temporal>
- **Síncrono:** <ex.: REST para operações que exigem resposta imediata>

### 3.3. Dados e persistência

*Onde os dados vivem, quem é dono de quê e como a consistência é tratada.*

- <ex.: cada serviço tem seu próprio banco; sem tabelas compartilhadas>
- <migrações, retenção, backup, consistência eventual>

### 3.4. Diagrama (opcional)

*Todo diagrama é Mermaid, nunca ASCII. Use `flowchart` para componentes e `sequenceDiagram` para
trocas entre partes. Um diagrama por fluxo, com os mesmos nomes de componente usados no texto.*

```mermaid
flowchart LR
  Client["Cliente"] -->|"HTTPS"| API["API"]
  API --> DB[("PostgreSQL")]
```

## 4. Alternativas Consideradas e Trade-offs

*Toda decisão arquitetural tem alternativas. Preencha ao menos a opção atual e a proposta.*

| Alternativa | Benefícios | Desvantagens |
|---|---|---|
| <Alternativa 1> | <pontos fortes> | <custos e riscos> |
| **<Proposta>** | <pontos fortes> | <custos e riscos> |
| <Alternativa 3> | <pontos fortes> | <custos e riscos> |

**Decisão:** <qual alternativa foi escolhida, por quê e o que foi conscientemente aceito>.

## 5. Impacto Esperado e Riscos

### 5.1. Impacto esperado

- **Organizacional:** <como o time e os processos mudam>
- **Operacional:** <deploy, observabilidade, manutenção>
- **Financeiro:** <custos de infraestrutura e esforço>
- **Produto/usuário:** <latência, disponibilidade, experiência> *(adicione se relevante)*

### 5.2. Riscos e desafios

| Risco | Impacto | Mitigação |
|---|---|---|
| <risco 1> | <o que acontece se ocorrer> | <como reduzir ou detectar> |
| <risco 2> | <impacto> | <mitigação> |
| <risco 3> | <impacto> | <mitigação> |

## 6. Plano de Implementação

*Fases incrementais, cada uma entregando valor e reduzindo risco. Diga o critério de sucesso de cada fase.*

1. **Fase 1:** <primeiro passo isolado; por que começar por ele; critério de sucesso>
2. **Fase 2:** <próximo recorte>
3. **Fase 3:** <evolução e generalização>

## 7. Referências

- <documento, issue, ADR, benchmark ou link externo>
- <protótipo ou spike relacionado em `.docs/`>