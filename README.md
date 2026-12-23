# Lumen Reader

**Leitor universal multiplataforma de livros, quadrinhos, mangás e revistas digitais.**

O Lumen Reader reúne arquivos pessoais e catálogos remotos autorizados em uma biblioteca organizada, com uma experiência de leitura adaptada a cada tipo de publicação. O objetivo é oferecer um leitor consistente em **Windows, Android e Web**, com suporte progressivo a formatos de ebooks, documentos, imagens e quadrinhos.

> **Estado do projeto:** protótipo em desenvolvimento. A interface inicial, importação de arquivos e cadastro temporário de fontes já estão no código. Os motores completos de leitura, persistência, indexação, tradução e distribuição ainda estão em implementação. A existência de uma extensão na lista de formatos desejados não significa suporte funcional concluído.

## Recursos planejados

- Biblioteca pessoal com coleções, séries, volumes, autores, tags e idiomas.
- Importação de arquivos individuais e diretórios, conforme as permissões de cada plataforma.
- Leitura de HQs e mangás em página única, página dupla, rolagem vertical e direção RTL (direita para esquerda).
- Leitura de ebooks com ajustes de fonte, tamanho, margens, tema e espaçamento.
- Leitura de PDFs e imagens, com zoom, ajuste à página e navegação.
- Marcadores, anotações, favoritos e progresso de leitura.
- Fontes configuradas pelo usuário: pastas locais, catálogos OPDS, links de sites/repositórios e links diretos de arquivos. Consulte [Importar links](docs/IMPORT_LINKS.md).
- Tradução assistida para o idioma escolhido, com extração de texto, OCR de páginas escaneadas e provedores intercambiáveis.
- Sincronização entre dispositivos como recurso opcional, sem enviar arquivos pessoais à nuvem por padrão.

## Como funciona

### Biblioteca e fontes
O usuário importa seus próprios arquivos, registra pastas locais ou adiciona catálogos remotos compatíveis. O indexador deverá identificar os formatos, obter metadados e capas quando possível e armazenar no banco local as referências, coleções e progresso. O conteúdo original permanece no dispositivo, salvo consentimento explícito para sincronização.

### Motor de leitura
Cada família de arquivos será processada por um adaptador específico:
- Quadrinhos compactados: CBZ/ZIP, CBR/RAR, CBT/TAR e CB7/7z.
- Ebooks: EPUB/EPUB3 e outros formatos abertos quando o parser for integrado.
- Documentos: PDF, TXT, HTML e demais formatos após integração do renderizador correspondente.
- Imagens: páginas individuais e sequências de imagens.

### Tradução durante a leitura
O leitor poderá escolher idioma de origem (automático ou manual) e idioma de destino. Em conteúdo textual, o app extrai parágrafos e preserva sua localização. Em HQs e mangás escaneados, o fluxo exige OCR, segmentação de balões, ordenação de leitura e uma camada de texto traduzido sobre a arte. O texto original continuará disponível para comparação.

A tradução poderá usar modelos locais quando a plataforma oferecer suporte e provedores remotos configuráveis quando o usuário autorizar. Credenciais de serviços externos não serão embutidas no aplicativo. A tradução automática de páginas inteiras exigirá ativação expressa do leitor.

## Plataformas e distribuição

| Plataforma | Entrega planejada |
|---|---|
| Windows | Pacote ZIP contendo o executável `.exe` e as bibliotecas necessárias; instalador poderá ser adicionado depois |
| Android | APK de release para instalação direta; assinatura de distribuição será configurada antes de uma versão estável |
| Web | Build Flutter publicado pelo Netlify ou outro host estático |

O navegador restringe o acesso ao sistema de arquivos. A versão Web usará seleção/upload de arquivos e APIs de acesso compatíveis com o navegador; ela não terá o mesmo acesso irrestrito a diretórios de um aplicativo desktop.

## Formatos desejados

CBZ, CBR, CBT, CB7, ZIP, RAR, 7Z, EPUB/EPUB3, MOBI, AZW/AZW3, FB2/FBZ, KEPUB, PDF, XPS, DjVu, TXT, RTF, DOCX, HTML/HTM, Markdown e imagens JPG/JPEG, PNG, WEBP, AVIF, GIF, BMP e TIFF.

DRM não será contornado. Arquivos protegidos ou formatos proprietários podem exigir tecnologia licenciada ou autorização do fornecedor.

## Catálogos por idioma e tipo

Consulte **[docs/CATALOGS.md](docs/CATALOGS.md)**. A lista separa livros, quadrinhos e mangás por idioma e prioriza domínio público, acesso aberto, bibliotecas e serviços oficiais. Cada obra pode ter condições territoriais e de licença próprias; catálogo público não significa autorização de redistribuição.

## Tecnologia

- Flutter/Dart para o aplicativo multiplataforma.
- SQLite local para metadados, fontes e progresso.
- Adaptadores de parser/renderização isolados por formato.
- Backend opcional para sincronização autenticada.
- GitHub Actions para testes e criação de artefatos de release.
- Netlify para hospedagem do cliente Web.

## Segurança, privacidade e direitos autorais

- Não contornar DRM nem redistribuir conteúdo protegido sem autorização.
- Validar arquivos compactados contra path traversal, arquivos maliciosos e expansão excessiva.
- Não executar scripts incorporados em documentos.
- Não enviar textos ou páginas para OCR/tradução remotos sem consentimento explícito.
- Não registrar conteúdo privado, tokens ou credenciais nos logs.
- Exibir licença e condições de acesso quando a fonte disponibilizar essa informação.

## Estado atual e próximos marcos

A branch `main` contém o scaffold Flutter, biblioteca inicial, importação de arquivos e cadastro local persistente de fontes (pastas, OPDS, sites e links diretos), além da documentação. A tela do leitor ainda é um placeholder. Próximos marcos: persistência SQLite, hosts nativos do Flutter, indexador local, leitores CBZ/EPUB/PDF, tradução por seleção, OCR e pipeline de CI/CD validado.

Consulte:
- [Arquitetura](docs/ARCHITECTURE.md)
- [Formatos desejados e limitações](docs/FORMAT_SUPPORT.md)
- [Catálogos por idioma](docs/CATALOGS.md)
- [Especificação de tradução](docs/TRANSLATION.md)
- [Entrega 0.2](docs/DELIVERY_0.2.md)

Contribuições são bem-vindas. Não envie obras protegidas por direitos autorais ao repositório. A licença do software será definida antes da primeira versão pública estável; ela não altera os direitos sobre os livros, HQs ou mangás catalogados.


## Google Drive
O conector Google Drive oferece autenticação OAuth, navegação de pastas compartilhadas e download de arquivos compatíveis. Consulte [configuração OAuth e permissões](docs/GOOGLE_DRIVE_OAUTH.md) e [arquitetura de conectores](docs/CONNECTORS.md). O leitor remoto por streaming e a integração automática à biblioteca continuam em implementação.
