# Arquitetura de conectores independentes

O Lumen Reader seguirá o conceito de fontes modulares inspirado no modelo de repositórios de extensões do Tachiyomi/Mihon, mas com uma API própria e multiplataforma.

## Conceito
Cada conector integra uma origem específica e fica separado do núcleo do leitor. O núcleo fornece biblioteca, pesquisa, favoritos, leitor e downloads; os conectores fornecem descoberta de séries/obras, capítulos/arquivos, metadados e URLs de conteúdo.

## Contrato
A primeira interface está em `lib/connectors/source_connector.dart`. O registro central está em `lib/connectors/source_connector_registry.dart`.

Cada conector deverá declarar:
- ID estável, nome, versão e idioma.
- Domínios e protocolos suportados.
- Métodos de pesquisa/listagem.
- Paginação e metadados de obra.
- Lista ordenada de capítulos/arquivos.
- Resolução de URL de download.
- Requisitos de autenticação e permissões.

## Segurança
A primeira versão não executará código arbitrário baixado de repositórios. Conectores externos devem ser declarativos (manifestos JSON + adaptadores suportados) ou executados em sandbox isolado, com permissões mínimas. A instalação de código de terceiros exige assinatura, origem confiável e consentimento. Esse cuidado é importante porque extensões podem ter acesso sensível ao aplicativo; o próprio Mihon alerta para o risco de repositórios e extensões não confiáveis.

## Google Drive — conector separado
O conector integrado `google-drive` reconhece links compartilhados de arquivos e pastas do Drive. A interface já permite cadastrar um link do Drive como fonte independente.

### Próxima fase de implementação
Para listar e importar obras de uma pasta:
1. Autenticar o usuário com Google OAuth.
2. Usar Google Picker ou Drive API para selecionar a pasta/arquivo autorizado.
3. Listar os itens com `files.list`, paginação e filtro pelo ID da pasta.
4. Exibir somente tipos suportados (CBZ, CBR, CB7, EPUB, PDF, imagens e ZIP).
5. Baixar o arquivo usando a API oficial, verificando tamanho, MIME type e integridade.
6. Importar para a biblioteca local, preservando nome, pasta de origem e metadados.

Links públicos podem permitir listagem com API key quando a pasta estiver compartilhada publicamente, mas pastas privadas exigem OAuth e permissões do usuário. Links que exigem login, autorização ou resource key devem continuar respeitando essas exigências. Não usar scraping de páginas do Drive nem tentar contornar restrições de acesso.

### Limitação atual
O conector desta entrega valida e salva links compartilhados, mas ainda não lista nem baixa os arquivos. A integração completa depende da configuração do projeto Google Cloud, OAuth consent screen, Drive API e credenciais seguras por ambiente. Não colocar client secrets ou API keys privadas no repositório público.

## Conectores planejados
- OPDS genérico.
- Google Drive.
- Komga.
- Kavita.
- Calibre-Web.
- WebDAV.
- Fontes web individuais, quando houver API ou permissão clara de integração.
