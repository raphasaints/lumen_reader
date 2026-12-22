# Netlify — Lumen Reader Web

## Objetivo
Publicar o cliente Flutter Web usando integração contínua com o GitHub.

## Configuração preparada
O arquivo `netlify.toml` aponta para `.netlify/build.sh`, que instala Flutter stable no ambiente de build, gera o host Web, resolve dependências e compila `build/web`.

## Criar o site na conta Netlify
A integração Netlify não está disponível nesta sessão. Para criar e conectar o projeto:
1. Abra https://app.netlify.com/start
2. Selecione GitHub e autorize o Netlify a acessar o repositório `raphasaints/lumen_reader`.
3. Configure o nome do site, por exemplo `lumen-reader`.
4. A branch de produção deverá ser `main`.
5. O arquivo `netlify.toml` já define o comando de build e a pasta publicada.
6. Clique em Deploy.

A documentação oficial descreve esse fluxo de importar repositório, conceder acesso, configurar publicação e conectar deploys contínuos: https://docs.netlify.com/start/quickstarts/deploy-from-repository/

## Resultado esperado
Após a conexão, cada atualização em `main` deverá disparar uma nova compilação e publicação. O endereço final será atribuído pelo Netlify, e só poderá ser divulgado depois de um deploy concluído.

## Limitações
- O navegador limita o acesso a pastas e arquivos locais.
- O build Web precisa compilar sem plugins nativos incompatíveis; alguns pacotes do pubspec ainda exigem revisão de compatibilidade Web.
- Não configure tokens de API no código público. Use variáveis de ambiente do Netlify para valores que possam ser usados com segurança no build, ou mantenha chaves privadas exclusivamente no backend.
