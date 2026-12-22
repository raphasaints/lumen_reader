# Tradução durante a leitura — especificação técnica

## Objetivo
Permitir que o leitor escolha qualquer idioma de destino suportado pelo provedor, sem alterar o arquivo original. A interface deve manter visível o idioma de origem detectado, o destino escolhido e o provedor utilizado.

## Experiência
- Ação de tradução no menu do leitor.
- Idioma de origem: automático ou seleção manual.
- Idioma de destino: seletor com pesquisa e favoritos.
- Modos: traduzir seleção, balão/parágrafo, página inteira (OCR) ou livro textual.
- Apresentação: painel lado a lado, overlay ou camada de texto; alternância imediata entre original e traduzido.
- Cache local por hash de conteúdo, idioma e versão do modelo; ação para limpar cache.
- Aviso antes de enviar texto/imagem a serviço remoto. Preferir extração local e tradução on-device quando disponíveis.

## Pipeline por formato
### EPUB / HTML / TXT / PDF com texto
Extrair texto estruturado e localização (capítulo, página, parágrafo). Traduzir em lotes pequenos, preservar marcação/estrutura e não regravar o arquivo original.

### CBZ / CBR / páginas em imagem
1. Decodificar a página.
2. OCR para reconhecer texto e coordenadas dos blocos.
3. Detectar balões, caixas, ordem de leitura e regiões.
4. Traduzir o conteúdo por bloco.
5. Renderizar texto em overlay usando tipografia e ajuste de tamanho, sem apagar o original na primeira versão.
6. Ferramenta opcional futura de inpainting para substituição visual do texto, com aviso de que a reconstrução de arte pode ser imperfeita.

## Camadas de implementação
- `TranslationProvider`: contrato abstrato para detectar idioma e traduzir texto.
- `OnDeviceTranslationProvider`: adaptador mobile com modelos offline quando o SO/provedor permitir.
- `CloudTranslationProvider`: adaptador de API no backend. Chaves nunca devem ser embutidas no aplicativo.
- `OcrProvider`: OCR local ou remoto com consentimento.
- `TranslationRepository`: cache e preferências.

O ML Kit oferece tradução on-device em mais de 50 idiomas no Android/iOS; é adequado para tradução simples e a qualidade varia por par de idiomas. O aplicativo deve avaliar os resultados e permitir provedor alternativo para maior fidelidade. Consulte https://developers.google.com/ml-kit/language/translation.

## Privacidade, custo e direitos
- Nunca traduzir automaticamente páginas em segundo plano sem opção explícita.
- Mostrar quando conteúdo sai do dispositivo, qual provedor o recebe e custos/limites, se houver.
- Não registrar conteúdo integral em logs.
- Não persistir credenciais no código ou no repositório.
- A tradução deve ser uma camada de leitura pessoal, não um mecanismo para republicar traduções de obras protegidas.
