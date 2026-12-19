# UroQuiz · EAU 2026

Banco de questões de Urologia para a prova de título (PROTISBU/TiSBU), baseado nas EAU Guidelines 2026.

- 924 questões comentadas no banco base, mais os lotes novos gerados pelo agente
- Flashcards com repetição espaçada (pergunta na frente, resposta no verso)
- Mini-aulas de revisão ao fim dos treinos
- Funciona offline e pode ser instalado no celular (PWA)

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | O app inteiro (HTML, CSS, JS e o banco base embutido) |
| `conteudo.json` | Lotes novos de questões, correções de gabarito e mini-aulas |
| `manifest.webmanifest`, `icons/` | Instalação no celular |
| `sw.js` | Uso offline |
| `netlify.toml` | Configuração do Netlify |

## Publicação

Site estático, sem build. No Netlify: *Add new site → Import from GitHub →* este repositório, com publish directory `.` e sem comando de build. Cada commit na `main` publica sozinho.

## Atualizar conteúdo

Novas questões, correções e mini-aulas entram em `conteudo.json`. O app aplica tudo ao abrir.

## Ainda não disponível nesta versão

Login, sincronização entre aparelhos, envio de sinalizações e métricas de uso dependem de um banco de dados (Supabase, previsto). Por enquanto o progresso fica salvo no navegador de cada aparelho.
