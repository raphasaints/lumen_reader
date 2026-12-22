# Matriz de formatos

A extensão reconhecida não significa que o arquivo já possa ser renderizado. O motor de leitura ainda está em implementação.

| Família | Formatos planejados |
|---|---|
| Quadrinhos | CBZ, CBR, CBT, CB7 |
| Livros | EPUB, EPUB3, MOBI, AZW, AZW3, FB2, FBZ, KEPUB |
| Documentos | PDF, XPS, DjVu, TXT, RTF, DOCX, HTML, HTM, Markdown |
| Imagens | JPG, JPEG, PNG, WEBP, AVIF, GIF, BMP, TIFF |
| Compactados auxiliares | ZIP, RAR, 7Z, TAR, GZ |

## Observações
- CBR/CB7/RAR/7Z exigem parsers compatíveis e testes de segurança.
- DRM não será contornado.
- AZW/AZW3 podem conter DRM ou variantes proprietárias.
- Formatos serão marcados como suportados somente após implementação e testes em Windows, Android e Web quando aplicável.
