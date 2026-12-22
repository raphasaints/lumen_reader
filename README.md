# Lumen Reader

Leitor multiplataforma de HQs, mangás, revistas e livros digitais.

## Status
Scaffold funcional em evolução. Esta versão contém a base Flutter, biblioteca com importação de arquivos e cadastro inicial de fontes locais e catálogos OPDS (URLs). O cadastro de fontes ainda é mantido em memória; não há indexação OPDS implementada nesta entrega.

## Plataformas planejadas
- Windows (desktop)
- Android
- Web

> O suporte efetivo a diretórios e arquivos depende das APIs e permissões disponíveis em cada plataforma. No navegador, o acesso ao sistema de arquivos é limitado pelas capacidades do browser.

## Requisitos
- Flutter stable / Dart 3.3 ou superior
- Node.js LTS (somente para desenvolvimento futuro do backend)

## Executar
Gere os projetos de plataforma (caso ainda não existam), instale dependências e execute:

```bash
flutter create . --platforms=windows,android,web
flutter pub get
flutter run -d chrome
```

Para Windows: `flutter run -d windows`. Para Android, conecte um dispositivo ou inicie um emulador e use `flutter run`.

## Estrutura
```
lib/
  app/                 # tema e composição do aplicativo
  core/                # modelos e utilitários
  features/
    library/           # biblioteca e importação
    reader/            # experiência de leitura (em evolução)
    sources/           # fontes locais e catálogos
backend/               # planejamento do serviço remoto
docs/                  # arquitetura, formatos e entregas
```

## Princípios
1. Os arquivos permanecem locais por padrão.
2. Sincronização em nuvem será opcional e exigirá consentimento explícito.
3. Fontes remotas serão adicionadas pelo usuário e respeitarão autenticação, termos e direitos autorais.
4. Não contornar DRM. Formatos protegidos só serão suportados com autorização e tecnologia licenciada.
5. Um formato só será anunciado como compatível após passar por testes específicos.

## Próximos marcos
- Persistência SQLite para livros e fontes.
- Varredura local incremental e segura.
- Leitura efetiva de CBZ, EPUB e PDF.
- Metadados, capas, marcadores e progresso de leitura.
- Catálogos OPDS com paginação e autenticação suportada.
