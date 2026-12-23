# Configuração OAuth do Google Drive

O conector usa a API oficial Google Drive v3 e OAuth 2.0 com escopo somente leitura. O aplicativo nunca deve pedir a senha do Google; o login acontece na tela oficial de consentimento Google.

## Corrigir o erro 403 access_denied durante os testes

Se a página do Google mostrar **“o app não concluiu o processo de verificação”**, disser que o app está em fase de testes e apresentar **Erro 403: access_denied**, a conta que está tentando entrar ainda não foi autorizada como testadora no projeto OAuth.

Isso é uma configuração do Google Cloud Console. Não pode ser corrigido apenas alterando o código do Flutter ou fazendo um deploy no Netlify.

1. Entre no [Google Cloud Console](https://console.cloud.google.com/).
2. Selecione o mesmo projeto Google usado para criar o Client ID configurado no Netlify.
3. Abra **Google Auth Platform → Audience (Público-alvo)**.
4. Mantenha o tipo de usuário como **External (Externo)** enquanto o app for usado fora de uma organização Google Workspace.
5. Em **Test users (Usuários de teste)**, clique em **Add users (Adicionar usuários)**.
6. Adicione a conta Google que aparece no login que falhou. Para o teste mostrado pelo proprietário do projeto, use a conta Google dele e confirme que ela foi salva na lista.
7. Aguarde alguns minutos e tente conectar novamente usando exatamente essa conta.

Enquanto o status de publicação estiver em **Testing (Teste)**, somente as contas cadastradas nessa lista poderão autorizar os escopos solicitados. O Google limita a lista a 100 testadores. Em projetos externos nesse modo, autorizações e refresh tokens podem expirar após sete dias, conforme os escopos e o fluxo utilizados.

## Credenciais e domínio Web

1. Em **Google Auth Platform → Clients**, abra a credencial OAuth do tipo **Web application**.
2. Confirme que o Client ID corresponde ao valor configurado no Netlify.
3. Em **Authorized JavaScript origins (Origens JavaScript autorizadas)**, adicione exatamente:
   `https://lumenreaderuniversal.netlify.app`
4. O fluxo Web atual usa o popup do `google_sign_in`. Para esse fluxo, a origem JavaScript é necessária; não invente uma URL de callback. Só cadastre **Authorized redirect URIs** se o código passar a usar um fluxo de redirecionamento com callback explícito. Quando necessário, a URL deve corresponder exatamente à callback implementada.
5. No Netlify, abra o projeto `lumenreaderuniversal` → **Environment variables** e configure:
   - Nome: `GOOGLE_OAUTH_CLIENT_ID`
   - Valor: Client ID completo terminado em `.apps.googleusercontent.com`
   - Não use o Client Secret nessa variável.
6. Dispare um novo deploy de produção depois de salvar a variável.

O script `.netlify/build.sh` injeta o Client ID no build Flutter por `--dart-define` e na meta tag usada pelo Google Sign-In.

## Antes de liberar para qualquer pessoa

O modo **Testing** é apropriado para desenvolvimento, não para lançamento público. Para usuários externos em produção, configure a tela de consentimento, domínio e política de privacidade, solicite a verificação de marca e dos escopos sensíveis/restritos que forem necessários. Não mude para produção esperando que isso, sozinho, remova os avisos de escopo não verificado.

Documentação oficial:
- [Gerenciar público-alvo e usuários de teste](https://support.google.com/cloud/answer/15549945)
- [Configurar a tela de consentimento OAuth](https://developers.google.com/workspace/guides/configure-oauth-consent)
- [Verificação de aplicativos OAuth](https://developers.google.com/identity/verification/authentication-verification)
- [Erros de configuração OAuth Web](https://developers.google.com/identity/oauth2/web/guides/error)

## Android

1. Registre o applicationId Android no projeto Google Cloud.
2. Configure SHA-1 e SHA-256 dos certificados de debug e release.
3. Crie credencial OAuth Android para o package name e fingerprints corretos.
4. Configure também o OAuth Web client como server client quando necessário pelo fluxo Android.
5. Não comite keystores, client secrets ou arquivos privados no repositório.

## Escopo e permissões

O escopo `drive.readonly` permite ler metadados e baixar conteúdo que a conta autorizada pode acessar. Ele pode exigir verificação OAuth antes de disponibilizar o app amplamente. Para testes, cadastre as contas como test users.

## Pastas públicas e privadas

Com login, o conector consulta conteúdo que a conta autenticada pode acessar, inclusive pastas privadas e itens compartilhados com ela. Para links públicos, a API ainda depende das permissões de compartilhamento e das cotas/restrições definidas pelo proprietário. Um link público não garante acesso irrestrito à API.

## Modos

- Remoto: `streamFile(fileId)` expõe o fluxo de bytes para o futuro motor de leitura remota sem baixar a obra inteira em um único buffer.
- Local: `downloadFile(fileId)` coleta o fluxo de bytes para salvar/importar o arquivo.

## Limitação desta etapa

O navegador de Drive lista arquivos e permite salvar arquivos compatíveis. A visualização remota dentro do leitor e a persistência automática na biblioteca ainda dependem do motor de leitura por bytes e do repositório de biblioteca. A tela de download atual usa o seletor de salvamento do dispositivo.
