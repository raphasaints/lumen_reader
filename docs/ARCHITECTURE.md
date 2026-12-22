# Arquitetura

## Cliente
Flutter/Dart como base compartilhada para Windows, Android e Web. A camada de apresentação não deve acessar diretamente bancos, rede ou parsers de arquivos.

## Camadas propostas
- **UI:** telas de biblioteca, leitura e fontes.
- **Application:** casos de uso (importar, indexar, abrir, sincronizar).
- **Domain:** Book, ReadingProgress, LibrarySource e contratos de repositório.
- **Infrastructure:** SQLite, file system adapters, parsers de formatos e clientes HTTP.

## Persistência
SQLite local para metadados, fontes e progresso. Backend futuro com PostgreSQL quando sincronização multi-dispositivo estiver habilitada. Arquivos originais permanecem no armazenamento do usuário por padrão.

## Backend futuro
NestJS/TypeScript, API REST, autenticação por tokens de curta duração e armazenamento S3 compatível opcional. A sincronização deve ser opt-in, criptografada em trânsito e nunca enviar documentos sem consentimento explícito.

## Segurança
- Validar extensão e conteúdo real do arquivo.
- Limitar tamanho, profundidade e taxa de expansão de arquivos compactados.
- Impedir path traversal ao extrair ZIP/CBZ.
- Não executar scripts incorporados a documentos.
- Não registrar credenciais, tokens ou caminhos privados em logs.
- Usar armazenamento seguro para credenciais.
- Respeitar DRM, licenças e direitos autorais.
