# FormulaBase - Cadastro Comunidade

Sistema completo de cadastro para comunidades e campanhas com formulário dinâmico, validação de CPF (sem duplicidade), exportação para Excel, impressão de fichas/listas em PDF e painel administrativo protegido por senha.

---

## 1. Conectar ao Supabase (`formulabase`)

1. Acesse seu painel no [Supabase](https://supabase.com/dashboard) e selecione o projeto **formulabase**.
2. Vá em **Project Settings** (ícone de engrenagem) > **API**.
3. Copie:
   - **Project URL** (ex.: `https://abcdefghijkl.supabase.co`)
   - **Project API Key (anon / public)** (chave pública)
4. Abra o arquivo `index.html` e cole essas duas informações no topo da tag `<script>`:
   ```javascript
   const SB_URL = "https://abcdefghijkl.supabase.co";
   const SB_KEY = "sua_chave_anon_publica_aqui";
   ```

---

## 2. Publicar no Git (GitHub / GitLab)

Abra o terminal na pasta do projeto e execute:

```bash
# 1. Se ainda não inicializou o git:
git init
git add .
git commit -m "feat: initial commit formulabase"

# 2. Conecte ao seu repositório no GitHub (crie um repo vazio no github.com):
git branch -M main
git remote add origin https://github.com/SEU_USUARIO/formulabase.git
git push -u origin main
```

---

## 3. Publicar na Vercel

### Opção A: Direto pelo painel da Vercel (Recomendado - deploy automático a cada push)
1. Acesse [vercel.com](https://vercel.com) e faça login com seu GitHub.
2. Clique em **Add New...** > **Project**.
3. Selecione o repositório `formulabase` e clique em **Import**.
4. Como é uma aplicação estática (HTML/CSS/JS), você não precisa configurar build command. Apenas clique em **Deploy**.
5. Em poucos segundos seu site estará no ar com link `https://formulabase-xxx.vercel.app`!

### Opção B: Pelo terminal com Vercel CLI
```bash
npx vercel
```
Basta seguir os passos no terminal para vincular sua conta e publicar.
