# NexaOsmium for HarmonyOS NEXT

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Español](README.es.md) | [Русский](README.ru.md) | **Português**

**NexaOsmium** é um projeto comunitário de terceiros para o Osmium, dedicado a criar o melhor cliente Osmium para HarmonyOS NEXT. Construído com **ArkTS** e **ArkUI**, liga-se às contas e serviços de sinalização oficiais do Osmium. A aplicação em si é operada e mantida pela **NexaCloud**, o núcleo é mantido pela **Osmium Team** e o projeto participa na **SinoFlare NorthStar Initiative**.

- Nome da aplicação: **NexaOsmium**
- Versão do cliente: **1.1.0**
- Versão do núcleo: **1.3.1.0**
- Versão do protocolo: **1.3.1.0**
- GitHub oficial: [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- Website oficial: nenhum
- Operação e manutenção: **NexaCloud** (aplicação) · **Osmium Team** (núcleo)
- Comentários e ajuda: **support@nexacloud.cn** ou [GitHub Issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Licença: **Licença Não Comercial NexaOsmium 1.0** (ver [LICENSE](LICENSE))
- Projeto participante na **SinoFlare NorthStar Initiative**

## Funcionalidades

- **Configuração inicial**: seleção de idioma (botões de opção circulares ao estilo HarmonyOS, com pesquisa, 10 idiomas) → seleção do formato do dispositivo (telemóvel, tri-fold, PC, PC dobrável, tablet). A escolha é guardada e pode ser alterada nas Definições; não é mostrada animação de arranque nem página de boas-vindas.
- **Adaptação ao formato do dispositivo**: PC e PC dobrável usam uma disposição ao estilo Windows (barra lateral + barra de título); tri-fold, tablet e telemóvel reorganizam-se de forma adaptativa conforme a largura da janela e o estado de dobragem.
- **Design visual**: estilo editorial monocromático Ink & Paper — temas duplos carvão quente `#111110` / papel quente `#F1EFE9`; sem cores de destaque saturadas; as ações principais são botões planos de inversão de tinta (fundo marfim com texto escuro no tema escuro, fundo quase preto com texto papel no tema claro), com contornos finos e raios reduzidos (botões 10, etiquetas 6, cartões 12), mantendo apenas cores semânticas suaves para pontos de estado e erros; logótipo geométrico «N» e conjunto completo de ícones; todos os ícones usam `SymbolGlyph` (`sys.symbol.*`, mapeados em `Icons.ets`).
- **Fluxos de conta reais**: início de sessão, registo, códigos de verificação por e-mail, recuperação de palavra-passe, autenticação em dois passos (2FA), início de sessão com chave de acesso, gestão de chaves de acesso e desafios CAPTCHA, todos suportados pelas APIs oficiais do Osmium.
- **Ligação e início de sessão de terceiros**: início de sessão com Google / QQ / WeChat e ligação ou desligação de contas de terceiros em «Eu»; a autorização é concluída no navegador do sistema e a aplicação consulta o resultado automaticamente. O estado da ligação e os fornecedores disponíveis são devolvidos pelo servidor em tempo real.
- **Streaming real**: sinalização WSS, transporte UDP, multimédia cifrada com AES-256-GCM e descodificação de vídeo nativa; descoberta de dispositivos, emparelhamento, histórico de ligações e arranque rápido usam dados oficiais reais. A sessão oferece um centro de controlo (perfis de qualidade, reencaminhamento de áudio, desligar) e uma barra inferior (controlo táctil, teclado, pedir atualização de fotogramas-chave, controlos, desligar).
- **Bloqueio da aplicação**: desativado por predefinição; pode ser ativado nas Definições. O PIN de 4 dígitos é guardado apenas no dispositivo e nunca é enviado. As chaves são derivadas com PBKDF2-SHA256 (100 000 iterações) e sal aleatório, com limite de tentativas falhadas, bloqueio temporário e atualização automática de hashes antigos.
- **Deteção de pressão da caneta**: «Definições → Controlos e entrada → Pressão da caneta» disponibiliza uma área de teste baseada em eventos táteis nativos do HarmonyOS, que mostra em tempo real a fonte de entrada (caneta / dedo / rato / outro), a pressão normalizada e o pico, a pressão em bruto, a inclinação e as coordenadas, com a espessura do traço a variar com a pressão. A pressão real depende do dispositivo e de uma caneta compatível; o protocolo de streaming do Osmium ainda não define um campo de pressão.
- **Leitura de QR**: pré-visualização da câmara e reconhecimento a partir da galeria com o HarmonyOS Scan Kit, além de introdução manual do código do dispositivo.
- **Multilingue**: 简体中文, 繁體中文, English, 日本語, 한국어, Français, Deutsch, Español, Русский, Português — a alteração tem efeito imediato.

## Informações de versão

| Componente | Versão |
| --- | --- |
| NexaOsmium | 1.1.0 |
| Núcleo Osmium | 1.3.1.0 |
| Versão do protocolo | 1.3.1.0 |
| Licença | Licença Não Comercial NexaOsmium 1.0 |

## Registo de alterações

### 1.1.0

1. Mudança de marca para NexaOsmium com novo logótipo, nome da aplicação, ecrã de arranque e página de início de sessão.
2. Reconstrução da interface de todas as páginas e unificação da linguagem de design clara / escura.
3. Adicionada a configuração inicial: seleção de idioma global → seleção do formato do dispositivo.
4. Interfaces adaptadas ao formato do dispositivo; o formato PC usa barra lateral e barra de título ao estilo Windows.
5. Otimização do ecrã de bloqueio da aplicação e reforço da segurança (PBKDF2-SHA256, limite de tentativas falhadas e bloqueio temporário).
6. Portados os fluxos de registo, recuperação de palavra-passe, 2FA e chaves de acesso da versão Android do GitHub (APIs reais).
7. Adicionada a ligação de contas de terceiros e o início de sessão de terceiros (Google / QQ / WeChat, fluxos OAuth reais).
8. Componentes ao estilo HarmonyOS Design: controlos do sistema, divisores finos, barra de separadores plana de largura total, temas claro / escuro e páginas secundárias unificados.
9. Atualizadas as informações do projeto e os textos multilingues.
10. Corrigida a sobreposição da navegação inferior: altura segura reservada para a área de gestos do sistema e margem inferior nos quatro separadores, pelo que a barra está sempre visível e não tapa o conteúdo.
11. Estética monocromática preto puro / branco puro: tela escura `#000000`, clara `#FFFFFF`, cartões cinzentos neutros e divisores finos, com um único destaque cobalto apenas para botões, interruptores e ligações; removidos todos os gradientes decorativos, brilhos, formas desfocadas e sombras coloridas; a navegação inferior passou a ser uma barra plana de largura total.
12. A página de registo mostra um aviso claro quando o registo está fechado no servidor e oferece o início de sessão com Google (o servidor só ativa atualmente o Google OAuth; a API de registo por e-mail devolve fechado).
13. Os separadores podem ser alternados por deslize horizontal; a navegação inferior permanece fixa e sincroniza o estado selecionado em tempo real; o conteúdo evita automaticamente a área de gestos do sistema.
14. Adicionada a página de deteção «Pressão da caneta» (Definições → Controlos e entrada): identifica a fonte de entrada da caneta através de eventos táteis ArkUI, mostra em tempo real a percentagem de pressão, o pico, a pressão em bruto (0–65535), a inclinação X/Y e as coordenadas, ajustando a espessura do traço conforme a pressão; a entrada com o dedo desenha normalmente e indica que não foi detetada caneta. Como o protocolo de streaming do Osmium não tem campo de pressão, atualmente a deteção e apresentação são apenas locais.
15. Redesenho visual e de interação: removidas a animação de arranque e a página de boas-vindas; introduzido o sistema de design carvão quente / papel quente com laranja brasa e redesenhados o logótipo geométrico «N» e o conjunto de ícones; reconstruídas a folha de ações do dispositivo («Ligar ao dispositivo» como ação principal + ações secundárias agrupadas), a barra lateral e a barra superior; refeitos o HUD da sessão, o centro de controlo, a barra de ferramentas inferior, a barra de entrada de teclado e os ecrãs de ligação / erro / desligação; a entrada «Captura de ecrã» não implementada foi substituída por «Atualizar» (voltar a pedir fotogramas-chave ao anfitrião); removidos os interruptores fictícios de microfone / área de transferência sem implementação no protocolo; destaques dos interruptores das Definições unificados em laranja brasa; removidos os azuis frios codificados nas páginas.
16. Terceiro redesenho visual «Ink & Paper»: removidos por completo o laranja brasa e outros destaques saturados e gradientes; a interface passou a um layout editorial monocromático; as ações principais foram unificadas em botões planos de inversão de tinta (texto alinhado à esquerda + seta final; fundo marfim no tema escuro, quase preto no tema claro); cartões e painéis ajustados a raios de 10–12 com contornos finos; interruptores, deslizadores, controlos segmentados, botões de opção, indicadores de passos e estados ativos da navegação passaram a tinta neutra; avisos de erro / sucesso convertidos em barras neutras com contorno e ícones semânticos suaves; Definições, Eu, Acerca de, Início de sessão, Registo, Recuperar palavra-passe, 2FA, Chaves de acesso, Bloqueio, Leitura de QR, Anfitrião, Pressão da caneta e Centro de mensagens convertidos para monocromático; ligações do GitHub em «Acerca de» e na ajuda atualizadas para `github.com/NexaCloud-CN/NexaOsmium`.
17. Atualização da licença e da documentação: mudança de MIT para a **Licença Não Comercial NexaOsmium 1.0** (uso, modificação e redistribuição não comerciais permitidos mediante manutenção dos avisos; publicação ou distribuição através de lojas de aplicações, mercados, gestores de pacotes, sites de partilha de software ou canais semelhantes proibida sem autorização escrita separada da NexaCloud; em caso de conflito, a restrição adicional prevalece sobre qualquer outra cláusula). Adicionado um README multilingue com inglês por predefinição e 10 idiomas, e atualizados a página Acerca de e os textos de licença multilingues na aplicação.
18. Atualização das informações do projeto: o repositório oficial passa a ser github.com/NexaCloud-CN/NexaOsmium; esclarecido que o NexaOsmium é um projeto comunitário de terceiros para o Osmium que visa ser o melhor cliente Osmium para HarmonyOS NEXT, que a aplicação é operada e mantida pela NexaCloud, o núcleo é mantido pela Osmium Team e o projeto participa na SinoFlare NorthStar Initiative; removida a entrada do website oficial e adicionada uma caixa de diálogo «Comentários e ajuda» (e-mail para support@nexacloud.cn ou GitHub Issues); adicionada a ligação de apoio Afdian apenas no README (não é mostrada na aplicação); alargada a restrição adicional da licença a APK, HAP, IPA, APPX/MSIX e qualquer outro pacote de instalação, bem como a sites de partilha de software, e esclarecido que é proibido listar em lojas de aplicações sem autorização da NexaCloud.

## Ambiente de compilação

- HarmonyOS NEXT SDK 6.0.2 (API 22) ou superior
- Ferramentas de compilação de linha de comandos do HarmonyOS (hvigor)
- Node.js 18+

## Compilação

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

O pacote não assinado é gerado em:

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

Assine o pacote com o seu próprio certificado de assinatura HarmonyOS e perfil antes de o instalar num dispositivo.

## Estrutura do projeto

```text
AppScope/                     Configuração e recursos de ícones da aplicação
entry/src/main/ets/
  common/                     Tema, mapeamento de ícones, i18n, layout responsivo
  components/                 Componentes de interface partilhados e configuração inicial
  models/                     Modelos de dados de conta, dispositivo, sessão e API
  pages/                      Páginas (início, sessão, definições, acerca de, idioma, bloqueio, ...)
  services/                   API do Osmium, identidade do dispositivo, controlo de sessão e serviços de anfitrião
  services/proto/             Implementação do protocolo (wire, crypto, UDP, sinalização)
  views/                      Vistas dos separadores principais
entry/src/main/resources/     Ícones e recursos estáticos
docs/                         Documentação do protocolo e do anfitrião
```

## Segurança e privacidade

- O repositório não contém credenciais de conta, tokens de acesso, chaves de dispositivo, nomes de anfitrião nem códigos de dispositivo.
- O estado de início de sessão e as chaves de emparelhamento são gerados em tempo de execução e guardados apenas na caixa de areia da aplicação (HarmonyOS Preferences).
- O PIN de bloqueio é guardado apenas como hash derivado com sal no dispositivo e nunca é enviado.
- O cliente liga-se apenas aos pontos finais oficiais do Osmium e não inclui telemetria nem análise de terceiros.

## Desenvolvimento e operação

- **NexaCloud** — operação e manutenção da aplicação — [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- **Osmium Team** — manutenção do núcleo
- Projeto participante na **SinoFlare NorthStar Initiative**

## Comentários e ajuda

- E-mail: [support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues: [github.com/NexaCloud-CN/NexaOsmium/issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Apoiar o projeto: [Afdian — ifdian.net/a/singapore](https://ifdian.net/a/singapore) (apenas no README, não é mostrado na aplicação)

## Licença

Distribuído sob a **NexaOsmium Noncommercial License 1.0**. O texto completo em inglês está em [LICENSE](LICENSE).

- O uso, a modificação e a redistribuição não comerciais são permitidos desde que os avisos de direitos de autor e de licença sejam mantidos.
- **Restrição adicional — distribuição em lojas de aplicações, mercados, gestores de pacotes e sites de partilha de software**: não obstante qualquer outra disposição desta licença, não pode publicar, distribuir ou disponibilizar o software ou qualquer obra derivada sob qualquer forma — incluindo, sem limitação, APK, HAP, IPA, APPX/MSIX ou qualquer outro pacote de instalação — através de lojas de aplicações, mercados de aplicações, gestores de pacotes, sites de partilha de software, portais de descarga, repositórios ou canais de distribuição semelhantes. Esta proibição inclui, sem limitação:
  - Huawei AppGallery
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - Qualquer site de alojamento de pacotes APK, HAP, IPA ou outros de terceiros, site de partilha de software, portal de descarga, repositório ou mercado (incluindo sites de partilha de software gratuitos e pagos)
- Esta proibição aplica-se quer a distribuição seja gratuita quer comercial. Qualquer distribuição através desses canais requer autorização escrita separada da NexaCloud (a titular dos direitos). Para os fins desta restrição adicional, a titular dos direitos é a NexaCloud. Sem autorização da NexaCloud, é proibido listar este projeto em qualquer loja de aplicações.
- Prevalência: em caso de conflito entre esta restrição adicional e qualquer outra disposição desta licença, prevalece esta restrição adicional.

## Isenção de responsabilidade

O NexaOsmium é um cliente comunitário para o ecossistema Osmium. Utilize-o apenas para aceder a dispositivos e contas que possui ou para os quais tem autorização expressa.
