# Entrega 0.2 — Gerenciador inicial de fontes

## Incluído
- Modelo de fonte da biblioteca.
- Tela de gerenciamento de fontes.
- Seleção de diretório local por seletor do sistema.
- Cadastro inicial de catálogo OPDS por URL.
- Validação básica de URLs HTTP/HTTPS.
- Remoção de fontes da lista em memória.

## Limitações
- Fontes não persistem ao reiniciar.
- O catálogo OPDS ainda não é consultado.
- O suporte à seleção de pastas varia conforme a plataforma.
- WebDAV, autenticação de catálogos, varredura recursiva, indexação e miniaturas não foram implementados.

## Próxima etapa
Persistir fontes e biblioteca no SQLite; implementar varredura incremental segura; interpretar feeds OPDS; adicionar testes automatizados e integração contínua para Windows, Android e Web.
