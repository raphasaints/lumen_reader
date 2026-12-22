# Tradução durante a leitura — especificação técnica

## Objetivo
Permitir ao leitor escolher idioma de origem (automático ou manual) e idioma de destino. A tradução não modifica o arquivo original: é uma camada visual independente, que pode ser desligada a qualquer momento.

## Experiência
- Botão de tradução na barra do leitor.
- Seletor de idioma de origem e destino.
- Traduzir seleção, parágrafo/balão, página ou capítulo.
- Modos de exibição: painel paralelo, overlay ou troca entre original e traduzido.
- Detecção automática com opção de correção manual.
- Cache local por conteúdo, par de idiomas e versão do modelo.
- Botão para limpar traduções armazenadas.

## Pipeline
### Livros e documentos com texto
Extrair o texto preservando parágrafos, marcação e referências de página. Enviar lotes pequenos ao provedor escolhido. Reassociar o resultado à posição original sem regravar o arquivo.

### HQs e mangás escaneados
1. Decodificar a página.
2. OCR para obter palavras e coordenadas.
3. Agrupar texto em blocos e balões.
4. Estimar ordem de leitura (incluindo RTL).
5. Traduzir cada bloco.
6. Renderizar tradução em overlay, preservando a opção de ver o original.
7. Em fase futura, oferecer reconstrução/inpainting opcional da área de texto; essa operação pode alterar a arte e deve ser claramente identificada.

## Arquitetura
- `TranslationProvider`: interface comum para detecção e tradução.
- `OnDeviceTranslationProvider`: modelos locais onde houver suporte à plataforma.
- `CloudTranslationProvider`: adaptador para API remota; chaves apenas no backend.
- `OcrProvider`: OCR local ou remoto, com consentimento.
- `TranslationRepository`: preferências e cache.

O Google ML Kit oferece tradução on-device em mais de 50 idiomas para Android/iOS, adequada a traduções simples. A qualidade depende do par de idiomas; modelos são baixados conforme necessário e a tradução entre idiomas não ingleses usa inglês como idioma intermediário. Para alta fidelidade, avaliar serviço de nuvem alternativo. Documentação: https://developers.google.com/ml-kit/language/translation.

## Privacidade e limites
- Não traduzir páginas inteiras em segundo plano sem consentimento explícito.
- Mostrar qual provedor processará o texto e se os dados sairão do dispositivo.
- Não colocar tokens de API no código cliente, no APK ou no GitHub.
- Não registrar textos originais, páginas ou traduções completas em logs.
- A tradução é para leitura pessoal; não deve ser usada para republicar traduções não autorizadas.
