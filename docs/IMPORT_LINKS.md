# Importar links e conectar repositórios

A tela **Fontes e diretórios** permite adicionar e manter salvas estas fontes:
1. **Pasta local** — registra uma pasta do dispositivo.
2. **Catálogo OPDS** — registra o endereço de um catálogo OPDS. OPDS é um padrão para navegação de catálogos digitais; o leitor ainda precisa implementar a leitura dos feeds, autenticação e importação/download dos itens.
3. **Site ou repositório por link** — salva o endereço de um site de quadrinhos, mangás ou livros e abre esse endereço no navegador.
4. **Link direto de arquivo** — salva um endereço HTTP(S) que aponta diretamente para um arquivo, como CBZ, CBR, EPUB ou PDF.

As fontes adicionadas ficam salvas localmente no navegador/dispositivo e continuam listadas depois de fechar e reabrir o aplicativo.

## Qual opção usar?
- Se o servidor oferecer endpoint OPDS, escolha **Catálogo OPDS**.
- Se for uma página comum de um site, escolha **Site ou repositório por link**.
- Se o endereço apontar diretamente para um arquivo, escolha **Link direto de arquivo**.
- Servidores próprios Komga, Kavita ou Calibre-Web podem expor OPDS; use o endpoint OPDS configurado no servidor.

## Limites desta entrega
Esta etapa salva e abre links externos. Ela ainda não navega automaticamente no catálogo OPDS, não baixa arquivos remotos e não extrai capítulos de sites HTML. Para isso, será necessário implementar um cliente OPDS e conectores específicos por site, respeitando permissões, termos de uso e direitos autorais.

Sites comuns usam HTML, scripts, sessões e estruturas próprias; não existe um formato universal para importar qualquer site. O Lumen Reader não deve contornar login, paywall, DRM ou controles de acesso.

## Sobre New HQ / NHQ
Há referências históricas ao Núcleo Quadrinhos (NHQ) como espaço de quadrinhos independentes brasileiros, mas não foi possível confirmar um feed OPDS público atual e compatível. Se o site estiver acessível, pode ser cadastrado como link de site; importação automática depende de verificar a estrutura atual e a autorização de acesso.
