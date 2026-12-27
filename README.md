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

## Login (Supabase)

Cadastro com nome, data de nascimento, e-mail e senha, com recuperação de senha por e-mail. Com a conta, histórico, caderno de erros e flashcards sincronizam entre aparelhos, e as sinalizações de questões vão para a tabela `sinalizacoes`. Nome e nascimento ficam na tabela `perfis`. Login com Google ou Apple é opcional (`providers` em `config.js`).

1. Crie um projeto em supabase.com e rode `supabase/schema.sql` no SQL Editor.
2. Em Authentication → URL Configuration, use `https://uroquiz.netlify.app` como Site URL e Redirect URL.
3. Preencha `config.js` com a Project URL e a chave anon/publishable.

Com `config.js` vazio, o app roda só no modo local.
