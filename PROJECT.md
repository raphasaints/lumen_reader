# Lumen Reader

**Lumen Reader** é um projeto de leitor digital multiplataforma para organizar e ler livros, quadrinhos, mangás, graphic novels e revistas. A visão do produto é oferecer uma biblioteca unificada para arquivos pessoais e catálogos remotos autorizados, com experiência de leitura adaptada a cada formato e idioma.

## O que o aplicativo pretende fazer

- Reunir em uma biblioteca os arquivos selecionados pelo usuário.
- Organizar coleções, séries, volumes, autores, tags, idiomas e progresso.
- Abrir quadrinhos em páginas, página dupla, rolagem vertical e direção RTL (direita para esquerda) para mangás.
- Ler ebooks refluíveis, documentos e imagens com controles de tipografia, zoom, tema, marcadores e anotações.
- Adicionar diretórios locais, dispositivos removíveis e catálogos remotos compatíveis.
- Descobrir e importar obras disponibilizadas legalmente por bibliotecas, projetos de domínio público, autores e editoras.
- Oferecer tradução assistida de textos selecionados ou de conteúdo reconhecido na página, com idioma de origem automático ou manual e idioma de destino definido pelo leitor.
- Manter arquivos locais por padrão; sincronização ou processamento remoto de conteúdo deve ser opcional e claramente informado.

## Como funciona

### 1. Biblioteca e fontes
O usuário importa arquivos ou registra pastas e catálogos compatíveis. O indexador lê metadados, identifica o formato, extrai capas quando possível e mantém referências para o local original do arquivo. A aplicação não deve copiar ou enviar a coleção para a nuvem sem consentimento.

### 2. Motor de leitura
Cada família de arquivo usa um adaptador dedicado:
- Quadrinhos compactados: CBZ/ZIP, CBR/RAR e CB7/7z.
- Ebooks: EPUB e formatos abertos compatíveis.
- Documentos: PDF e outros formatos somente quando o respectivo renderizador estiver integrado.
- Imagens: páginas individuais e sequências de imagens.

A extensão do arquivo não garante compatibilidade: um formato só será apresentado como plenamente suportado quando o parser e o renderizador tiverem sido implementados e testados.

### 3. Tradução durante a leitura
O recurso de tradução será construído em camadas:
1. Seleção de um balão, parágrafo, legenda ou trecho textual.
2. Extração de texto por camada textual do documento ou OCR quando a página for imagem.
3. Detecção/seleção do idioma de origem e seleção do idioma de destino.
4. Tradução por provedor intercambiável, com opção on-device onde houver suporte.
5. Exibição como painel, sobreposição ou substituição visual opcional; o original sempre poderá ser restaurado.
6. Cache local configurável e controle para não enviar páginas ou textos a serviços externos sem consentimento.

Em mangás e HQs escaneados, tradução visual completa exige OCR, segmentação de balões, ordenação de leitura e composição tipográfica. O produto deve apresentar isso como recurso em evolução, não como uma capacidade já pronta.

## Plataformas planejadas

- **Windows:** aplicativo desktop instalável (.exe ou pacote MSIX conforme o pipeline de distribuição).
- **Android:** pacote APK para instalação direta e, futuramente, publicação em loja.
- **Web:** aplicação acessível pelo navegador, hospedada em serviço estático como Netlify. O navegador possui limitações de acesso ao sistema de arquivos e depende das APIs e permissões que oferece.

## Formatos desejados

CBZ, CBR, CBT, CB7, ZIP, RAR, 7Z, EPUB/EPUB3, MOBI, AZW/AZW3, FB2/FBZ, KEPUB, PDF, XPS, DjVu, TXT, RTF, DOCX, HTML/HTM, Markdown e imagens JPG/JPEG, PNG, WEBP, AVIF, GIF, BMP e TIFF.

DRM não será contornado. Formatos proprietários ou protegidos podem exigir licença, autorização ou suporte do próprio fornecedor.

## Catálogos e diretórios de conteúdo

O Lumen Reader deve priorizar fontes que autorizem download, empréstimo ou leitura. Consulte [CATALOGS.md](docs/CATALOGS.md) para links separados por idioma e tipo de conteúdo. Catálogos de descoberta não significam que todos os itens estejam liberados para download irrestrito; valem as condições de cada obra, país e biblioteca.

## Estado atual do código

A branch `main` contém um scaffold Flutter, tela inicial da biblioteca, importação de arquivos selecionados e cadastro temporário de diretórios e URLs OPDS. O leitor ainda é uma tela placeholder. Persistência, indexação real, parsers, tradução, testes e publicação ainda estão em desenvolvimento.

## Stack prevista

- Flutter/Dart para Windows, Android e Web.
- SQLite local para catálogo, fontes e progresso.
- Camadas de parser/renderização por formato.
- Serviço remoto opcional para sincronização, usando API autenticada e banco relacional.
- GitHub Actions para testes e geração de artefatos de release.
- Netlify para o cliente Web estático.

## Princípios de segurança e direitos

- Não contornar DRM nem remover proteções de arquivos.
- Não redistribuir obras protegidas por direitos autorais sem autorização.
- Validar arquivos compactados contra path traversal, arquivos maliciosos e expansão excessiva.
- Não executar scripts embutidos em documentos.
- Não transmitir documentos ou páginas para OCR/tradução na nuvem sem autorização explícita.
- Usar armazenamento seguro para tokens e credenciais.
- Exibir a fonte, a licença/condição de acesso e o idioma quando conhecidos.

## Contribuição

Issues e pull requests são bem-vindos. Não envie arquivos de livros ou quadrinhos protegidos por direitos autorais ao repositório. Prefira amostras de teste próprias, licenciadas ou de domínio público.

## Licença do software

A licença do código será definida antes da primeira distribuição pública estável. A licença do software não altera os direitos sobre livros, HQs, mangás ou outros conteúdos catalogados.
