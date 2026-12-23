# Configuração OAuth do Google Drive

O conector usa a API oficial Google Drive v3 e OAuth 2.0 com escopo somente leitura. O aplicativo nunca deve pedir a senha do Google; o login acontece na tela oficial de consentimento Google.

## Google Cloud Console
1. Crie ou selecione um projeto em https://console.cloud.google.com/.
2. Ative Google Drive API.
3. Configure a tela de consentimento OAuth, nome do app, e-mail de suporte e usuários de teste enquanto o app estiver em desenvolvimento.
4. Crie credenciais OAuth 2.0 para Web application e adicione a origem autorizada https://lumenreaderuniversal.netlify.app.
5. Copie o Client ID (não o Client Secret) para a variável de ambiente Netlify GOOGLE_OAUTH_CLIENT_ID.
6. Dispare um novo deploy após salvar a variável.

## Android
1. Registre o applicationId Android no projeto Google Cloud.
2. Configure SHA-1 e SHA-256 dos certificados de debug e release.
3. Crie credencial OAuth Android para o package name e fingerprints corretos.
4. Para obter access token para a Drive API, configure também o OAuth Web client como server client quando necessário pelo fluxo Android.
5. Não comite keystores, client secrets ou arquivos privados no repositório.

## Escopo e verificação
O escopo drive.readonly permite ler metadados e baixar conteúdo que a conta autorizada pode acessar. É um escopo sensível/restrito no ecossistema Google e pode exigir verificação OAuth antes de disponibilizar o app amplamente. Para testes, cadastre contas como test users.

## Pastas públicas e privadas
Com login, o conector consegue consultar arquivos compartilhados publicamente e conteúdo privado permitido à conta autenticada. O compartilhamento público não remove limites de download, cota, proteção contra abuso ou restrições do proprietário.

## Modos
- Remoto: streamFile(fileId) expõe o fluxo de bytes para o futuro motor de leitura remota sem baixar a obra inteira em um único buffer.
- Local: downloadFile(fileId) coleta o fluxo em memória para salvar/importar o arquivo.

## Limitação desta etapa
O navegador de Drive já lista arquivos e permite salvar arquivos compatíveis. A visualização remota dentro do leitor e a persistência automática na base da biblioteca ainda dependem do motor de leitura por bytes e do repositório de biblioteca. A primeira tela de download usa o seletor de salvamento do dispositivo.