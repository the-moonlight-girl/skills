---
name: ux
description: Mapa do processo de UX/UI do projeto — skills ux-briefing, ux-references, ux-direction, ux-design e ux-handoff sobre FigCraft. Registro de intenção para o próximo projeto; as skills em si ainda não estão implementadas.
---

# UX/UI — mapa do processo

Processo de exploração visual em estágios, com o **FigCraft** (open-source, Rust) como canvas e
markdown fino no repo como memória. A ideia: o agente entende o contexto, monta referências num
quadro, explora direções em outro quadro, desenha e prototipa no FigCraft (via MCP/CLI) e entrega
handoff versionado num repo de design.

> **Status:** planejado. Implementar em um próximo projeto. Este arquivo existe para não
> esquecer o desenho do processo. O template do VDED antigo está em
> [references/VDED.template.md](references/VDED.template.md) e pode informar os conteúdos.

## Por que FigCraft

- **Boards** nativos (sticky notes, conectores, templates) — servem para referências e direções.
- Arquivos `.figcraft` são arquivos no disco → versionáveis num repo de design.
- **Dev Mode**: medidas, anotações, *ready for dev*, *Compare changes*; codegen inclui **Flutter**.
- **Agent-ready**: 400+ comandos unificados (UI, `figcraft-cli`, canal JSON, **servidor MCP**).
- Risco: early alpha (~49% de paridade pela estimativa deles). Manter o processo tool-agnostic
  nas bordas (briefing/decisões/handoff em markdown) para sobreviver a troca de ferramenta.

## Skills previstas

| Skill | Estágio | O que faz | Artefato |
|---|---|---|---|
| `/ux-briefing` | 1 · Briefing | Contexto do projeto para o agente: objetivo, restrições, não-escopo, público, estado atual. | `<slug>/00-briefing.md` |
| `/ux-references` | 2 · Referências | Busca em bibliotecas (Mobbin, Refero) e na web; monta o mapa de referências do projeto com prints e anotações. | Board FigCraft de referências + fontes citadas |
| `/ux-direction` | 3 · Direções | Explora 2–3 direções visuais, compara e seleciona; registra o racional e o ledger de decisões. | Board FigCraft de direções + `DECISIONS.md` |
| `/ux-design` | 4 · Design e protótipo | Design system, telas e protótipo interativo no FigCraft (via MCP/CLI). | `.figcraft` + protótipo navegável |
| `/ux-handoff` | 5 · Handoff | Anotações Dev Mode, exports, critérios de aceite, commit no repo de design. | `handoff.html` (fonte da verdade) + exports |

## Forma do processo

```
repo de design/
└── <slug>/
    ├── 00-briefing.md          # contexto para o agente
    ├── DECISIONS.md            # ledger de decisões (o que e por quê)
    ├── references.figcraft     # Board de referências
    ├── directions.figcraft     # Board de direções
    ├── <nome>.figcraft         # design + protótipo
    └── handoff/
        ├── index.html          # protótipo final (estados)
        ├── handoff.html        # tokens, componentes, estados, movimento, a11y
        └── assets/
```

## Princípios

1. **Markdown fino, canvas rico.** Briefing, decisões e handoff em markdown/HTML legíveis por
   git; a exploração visual vive no FigCraft.
2. **Uma decisão, um registro.** Toda escolha de direção, token ou componente entra no
   `DECISIONS.md` com data e porquê (a lição do `spec-kit-design-system`).
3. **Handoff é contrato, não print.** Estados, tokens, medidas e critérios verificáveis — o
   `handoff.html` da Linha Aberta é o exemplo de referência.
4. **O agente opera via MCP.** Preferir `figcraft-cli` / MCP a screenshots e descrever o canvas.
5. **Requisitos visuais como cenários.** Quando um comportamento de UI for verificável, escrever
   como requisito + cenário (estilo OpenSpec), para o front Flutter consumir sem ambiguidade.

## Referências de processo

- [VDED.template.md](references/VDED.template.md) — estágios do Visual Direction Exploration
  Document antigo (briefing, exploração, avaliação, direção, spec, validação, handoff).
- `handoff.html` da Linha Aberta (repo `mia`, `.docs/design/prototype/linha-aberta/`) — exemplo
  de folha de handoff com tokens, componentes, estados e limites.
- OpenSpec (engenharia) — o lado de specs de software; este processo é o par de design.
