# Bibliotecas de ícones de serviços Huawei Cloud para draw.io

[![CI](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml/badge.svg)](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/wallacelw/drawio-libraries)](https://github.com/wallacelw/drawio-libraries/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

🌐 **Idioma**: [English](./README.md) | **Português**

[draw.io](https://www.drawio.com/) é uma ferramenta multiplataforma livre e de
código aberto para diagramas, que roda no navegador ou no desktop. Com as
bibliotecas deste repositório você pode desenhar arquiteturas de sistemas
[Huawei Cloud](https://www.huaweicloud.com/intl/pt-br/).

As 16 bibliotecas espelham o [catálogo oficial de
produtos](https://www.huaweicloud.com/intl/en-us/product/): 14 categorias de
serviço, mais uma categoria **Geral** de ícones agnósticos de fornecedor
(Internet, DC on-premises, usuários, dispositivos, infraestrutura
genérica) e uma biblioteca de **Grupos** com formas de contêiner de
arquitetura. Os ícones de catálogo são a arte colorida oficial do
Console e das páginas de produto — veja todos os serviços em
[SERVICES.md](./SERVICES.md) (em inglês).

Escolha o fluxo que combina com seu jeito de desenhar:

| Fluxo | Ideal para | Configuração |
|---|---|---|
| **1 — draw.io na web** | Diagramas rápidos, nada para instalar | Um clique |
| **2 — draw.io Desktop** | Máquinas offline / sem internet | Download + importação única |
| **3 — VS Code + agente de IA** | Diagramas como código, gerados por IA | Editor + agente + uma linha |

## 🚀 Fluxo 1 — draw.io na web (um clique)

Abra o [app.diagrams.net](https://app.diagrams.net) com **todas as 16
bibliotecas carregadas de uma vez** — cada categoria aparece como seu próprio
grupo no painel **Formas** à esquerda. Nada para baixar ou descompactar:

[**Adicionar todas as bibliotecas ao draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20AI.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Analytics.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Business%20Applications.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Compute.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Containers%20%26%20Middleware.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Databases.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Developer%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20General.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Huawei%20Cloud%20Stack.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Media%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Migration%20%26%20O%26M%20Management.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Networking.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Security.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Storage.xml)

O link carrega as bibliotecas direto do [GitHub](https://github.com/wallacelw/drawio-libraries),
fixado na tag de release `v4.0.0`, então ele sempre serve uma versão
publicada.

## 💿 Fluxo 2 — draw.io Desktop no Windows 11 (online ou offline)

1. Instale o [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)
   (`winget install JGraph.Draw`) se ainda não tiver.
2. Baixe o zip da release mais recente (`drawio-libraries-<tag>.zip`) na
   página de [Releases](../../releases) e extraia-o.
3. No draw.io, clique em **File > Open Library from > Device…** e abra cada
   XML do zip extraído — os 16 XMLs ficam no nível superior dele.
   Configuração única (o draw.io aceita um arquivo por vez); cada
   categoria então aparece como seu próprio grupo no painel de Formas.

   <img src="img/drawio-install-library.gif" width="480" alt="Adicionando bibliotecas ao draw.io" />

4. Para remover uma biblioteca depois, clique no **X** ao lado do nome dela no
   painel de Formas.

   <img src="img/drawio-remove-library.gif" width="480" alt="Removendo uma biblioteca do draw.io" />

## 🧩 Fluxo 3 — VS Code + seu agente de código com IA

Desenhe arquiteturas Huawei Cloud conversando com seu agente de código. O
editor e o agente são ferramentas separadas que se encontram no arquivo
`.drawio`: o VS Code renderiza, o agente escreve e edita.

> **A combinação documentada é VS Code + [opencode](https://opencode.ai)** —
> os passos abaixo a usam. Outras combinações funcionam igualmente bem:
> Claude Code, Cursor ou qualquer agente com suporte a skills/MCP no
> lugar do opencode, e qualquer editor que abra arquivos `.drawio` no
> lugar do VS Code.

### Configuração (uma vez)

1. **Editor** — uma linha na máquina onde você edita (seu laptop ou
   desktop, não o servidor) configura o VS Code, a extensão
   [Draw.io Integration](https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio)
   (`hediet.vscode-drawio`) e as bibliotecas nas **configurações de
   usuário** do VS Code:

   **Windows 11** (PowerShell):

   ```powershell
   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex
   ```

   **Linux / macOS** (bash):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.sh | bash
   ```

   Os dois comandos são o mesmo script em linguagens gêmeas; cada um
   pede até três passos e pula o que já está pronto: instalar o
   VS Code se estiver ausente (winget no Windows 11, snap ou pacote
   da distribuição no Linux), instalar a extensão se estiver ausente
   (`code --install-extension`), e instalar as formas num caminho que
   você escolhe (padrão `~/.drawio-shapes`) e ligá-las às suas
   configurações de usuário — caminhos absolutos, então elas aparecem
   em **toda** janela, incluindo workspaces Remote-SSH em outras
   máquinas. Seu `settings.json` recebe backup antes de ser alterado,
   e execuções seguintes o deixam em paz (os caminhos nunca mudam).
   No WSL, execute a linha PowerShell no lado Windows — o VS Code lê
   as configurações de lá.

   Resta um passo no editor (uma vez só): a extensão só exibe
   automaticamente a seção *General* nativa dela, então abra um
   arquivo `.drawio`, clique em **More Shapes** (o **+** no topo do
   painel esquerdo), marque **hwc-shapes** em *Custom Libraries* e
   clique em **Apply** — as 16 seções então aparecem em todo diagrama
   que você abrir; o editor lembra a escolha. Abra arquivos `.drawio`
   com o editor padrão **Draw.io**, não com o *Draw.io Inline Editor*
   experimental (ele aparece no "Reopen Editor With…" mas é limitado).

   Arquivos `.drawio` abrem como abas visuais mas continuam sendo XML
   em texto puro por baixo — diffs e merges funcionam como em
   qualquer código.

2. **Agente** — instale o [opencode](https://opencode.ai/terminal), ou
   use o agente que você já tem (Claude Code, Cursor e outros agentes
   com suporte a skills também funcionam).

3. **Skill** — dê ao agente o conhecimento de draw.io: siga a
   [documentação oficial do draw.io MCP server e plugins](https://www.drawio.com/docs/manual/generate/drawio-mcp-server/)
   para seu assistente — o plugin/skill de draw.io para opencode e
   Claude Code, o MCP App Server hospedado, ou o tool server
   `npx @drawio/mcp`.

4. **Formas** — uma linha na raiz do seu projeto (sua máquina ou o
   servidor SSH — onde o projeto mora) instala as formas para o
   agente:

   **Windows 11** (PowerShell):

   ```powershell
   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex
   ```

   **Linux / macOS** (bash):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
   ```

   Ambos mostram a árvore completa de `drawio-shapes/` e pedem uma
   confirmação antes de escrever qualquer coisa (`-Yes` / `--yes`
   pula o prompt):

   - `libraries/` — as 16 bibliotecas draw.io
   - `icons/<Categoria>/<Serviço>.svg` — os 238 SVGs puros que seu
     agente pode embutir em qualquer lugar
   - `groups/` — os 11 modelos de contêiner que seu agente pode
     copiar para os diagramas
   - `README.md` — a referência para o agente (exemplo completo,
     inventário de grupos, validação, legibilidade)
   - `.version` + `.sha256` — marcadores usados para atualização e
     verificação de integridade

   Ele também adiciona uma seção marcada no `AGENTS.md` do projeto
   com as instruções completas para o agente: **qualquer pedido de
   arquitetura ou diagrama é respondido com um arquivo `.drawio`**
   (nunca ASCII art ou Mermaid), **`docs/architecture.drawio` é a
   única fonte da verdade, atualizado no mesmo commit da mudança no
   código que a afeta**, e as receitas exatas de ícones e grupos
   (estilos data-URI sem marcador, posicionamento do badge dos
   grupos, regras de arestas e validação). Os dois textos podem ser
   revisados na pasta [`agents/`](agents/) do repositório e são
   copiados verbatim pelos instaladores.
   Sem sudo; escreve apenas dentro do seu projeto.

   As duas linhas de comando reconhecem a versão instalada e são
   idempotentes: executar de novo atualiza quando existe um release
   mais novo, verifica cada arquivo contra o `.sha256` e restaura
   arquivos modificados ou ausentes (arquivos extras são
   preservados), e pula o que já está pronto — execuções atualizadas
   terminam com "nothing to do". `--ref <tag>` fixa uma versão,
   `--dir` muda o diretório de destino, `--yes` pula os prompts
   (`-Ref`/`-Dir`/`-Yes` no PowerShell).

### Usando

Peça um diagrama em linguagem natural — *"crie um .drawio de uma
arquitetura Huawei Cloud: um ELB na frente de dois servidores ECS, RDS
atrás deles e um cluster MRS"*. Seu agente segue a seção no
`AGENTS.md` (as regras) e o `drawio-shapes/README.md` (a referência),
escreve o arquivo usando as formas, a extensão renderiza, e iterar no
chat atualiza o diagrama conforme o XML muda. Recarregue a janela do
VS Code uma vez após a primeira configuração para as novas
configurações terem efeito.

## 🌟 Exemplo de arquitetura

<img src="img/architecture.png" width="480" alt="Exemplo de diagrama de arquitetura Huawei Cloud" />

## 📚 Conteúdo das bibliotecas

**238 ícones (225 ícones de serviços Huawei Cloud em 14 categorias +
13 ícones Gerais agnósticos de fornecedor), mais 11 grupos de
arquitetura.** A lista completa — cada serviço com seu ícone e uma
descrição de uma linha — está em [SERVICES.md](./SERVICES.md) (em
inglês).

| Biblioteca | Formas |
|---|---|
| [AI](./SERVICES.md#ai-39) | 39 |
| [Analytics](./SERVICES.md#analytics-15) | 15 |
| [Business Applications](./SERVICES.md#business-applications-21) | 21 |
| [Compute](./SERVICES.md#compute-17) | 17 |
| [Containers & Middleware](./SERVICES.md#containers--middleware-17) | 17 |
| [Content Delivery & Edge Computing](./SERVICES.md#content-delivery--edge-computing-4) | 4 |
| [Databases](./SERVICES.md#databases-19) | 19 |
| [Developer Services](./SERVICES.md#developer-services-25) | 25 |
| [General](./SERVICES.md#general-13) | 13 |
| [Huawei Cloud Stack](./SERVICES.md#huawei-cloud-stack-1) | 1 |
| [Media Services](./SERVICES.md#media-services-6) | 6 |
| [Migration & O&M Management](./SERVICES.md#migration--om-management-22) | 22 |
| [Networking](./SERVICES.md#networking-12) | 12 |
| [Security](./SERVICES.md#security-17) | 17 |
| [Storage](./SERVICES.md#storage-10) | 10 |
| [Groups](./SERVICES.md#groups-container-shapes) | 11 |

## 🗂 Grupos (formas de contêiner)

A biblioteca **HWC Groups** traz 11 formas de contêiner de arquitetura —
a hierarquia de rede (**Huawei Cloud**, **Região**, **AZ**, **VPC**,
**Sub-rede**, **Security Group**), limites híbridos (**Enterprise DC**,
**HCS**) e limites de cluster (**CCE**, **AS**, **MRS**) — todos
contêineres uniformes de 160x120. No editor os grupos funcionam como
contêineres: nós soltos dentro deles tornam-se filhos e acompanham o
grupo quando você o move (quando presente, o badge é uma forma
separada — selecione ambos para movê-los juntos). Veja cada grupo
renderizado como aparece no draw.io em
[SERVICES.md](./SERVICES.md#groups-container-shapes).

## 🛠 Estrutura do repositório e como contribuir

```
.
├── libraries/                          # bibliotecas draw.io geradas — um XML por
│                                       # categoria, mais HWC Groups.xml (saída do build)
├── src/                                # fonte da verdade de tudo em libraries/
│   ├── icons/<Categoria>/<Serviço>.svg # um SVG por serviço, agrupado por categoria
│   ├── groups/<Grupo>.xml              # modelos de formas de grupo (XML mxGraphModel)
│   ├── groups/manifest.json            # ordem e metadados dos grupos
│   ├── manifest.json                   # ordem e metadados dos ícones por biblioteca
│   ├── libraries.json                  # quais bibliotecas existem e sua categoria
│   ├── descriptions.json               # descrição de uma linha por serviço e grupo
│   └── sources.json                    # página oficial de origem por serviço
├── tools/                              # os geradores (build, extract, links, services,
│                                       # render-groups) + os 4 gêmeos instaladores + o
│                                       # harness de CI — veja tools/README.md para o fluxo
├── agents/                             # os textos para agentes copiados verbatim pelos
│                                       # instaladores: agents-section.md (a seção do
│                                       # AGENTS.md) + README.md (o README do pacote) -
│                                       # revise antes de instalar
├── .github/workflows/                  # CI (validação + drift) e release (XMLs + zip)
├── .vscode/                            # conveniência para contribuidores ao editar ESTE
│                                       # repositório no VS Code (o Fluxo 3 usa suas
│                                       # configurações de usuário)
├── img/                                # mídias do README + renderizações de grupos (groups/)
├── SERVICES.md                         # catálogo por serviço gerado (ícones + descrições)
├── README.md / README.pt.md            # esta documentação (English / Português)
├── CHANGELOG.md                        # histórico de releases
├── LICENSE / NOTICE                    # licença MIT + avisos de marca Huawei
└── .gitignore
```

Para adicionar ou atualizar um ícone: coloque o SVG em `src/icons/<Categoria>/`,
adicione-o ao `src/manifest.json` (e ao `src/descriptions.json`, mais o
`src/sources.json` com a página oficial de origem), execute
`python3 tools/build.py` e `python3 tools/services.py`, atualize as tabelas
de conteúdo dos READMEs com `python3 tools/services.py --format readme`
(e as contagens no texto dos READMEs) e abra um pull request.
Mantenha os SVGs quadrados — qualquer viewBox quadrado serve (o conjunto
mistura 40×40 e 72×72; o build renderiza cada ícone com aspecto fixo) —
e use o nome oficial do serviço como título.

## 📄 Licença e avisos

O código e a documentação deste repositório estão licenciados sob a licença MIT —
veja [LICENSE](./LICENSE).

A arte dos ícones e os nomes dos serviços são © Huawei Technologies Co., Ltd.
Foram coletados das páginas públicas de produtos da Huawei Cloud e são
redistribuídos aqui para interoperabilidade de diagramas de arquitetura, sem
qualquer alegação de propriedade ou endosso oficial — exceto os 13 ícones
**Gerais** agnósticos de fornecedor, que são arte original licenciada sob
a licença MIT. **Huawei Cloud** e os nomes dos serviços são marcas da
Huawei — veja [NOTICE](./NOTICE).

## 📝 Changelog

Veja [CHANGELOG.md](./CHANGELOG.md).
