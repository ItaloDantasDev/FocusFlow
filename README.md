# FocusFlow 🎯

Sistema moderno de gerenciamento de tarefas e tempo.  
**Stack:** React + Vite + TypeScript + Tailwind CSS + Supabase + Vercel

---

## Pré-requisitos

- Node.js 18+
- Conta no [Supabase](https://supabase.com) (gratuito)
- Conta na [Vercel](https://vercel.com) (gratuito, para deploy)

---

## 1. Setup do Supabase

1. Crie um projeto em [supabase.com](https://supabase.com)
2. Vá em **SQL Editor** e execute o conteúdo do arquivo `schema.sql`
3. Copie a **URL** e a **anon key** do projeto (Settings → API)

---

## 2. Configurar variáveis de ambiente

```bash
cp .env.example .env
```

Edite o `.env`:

```env
VITE_SUPABASE_URL=https://xxxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJ...
```

---

## 3. Instalar e rodar

```bash
npm install
npm run dev
```

Acesse [http://localhost:5173](http://localhost:5173)

---

## 4. Deploy na Vercel

```bash
npm install -g vercel
vercel
```

Configure as mesmas variáveis de ambiente no painel da Vercel:  
**Project Settings → Environment Variables**

---

## Estrutura do projeto

```
src/
├── components/
│   ├── ui/          # Componentes reutilizáveis (Modal, Toast, Spinner…)
│   ├── tasks/       # TaskCard, TaskForm
│   ├── auth/        # AuthForm
│   ├── layout/      # Sidebar, AppLayout
│   └── dashboard/   # StatCard
├── pages/           # Dashboard, Tasks, Pomodoro, Categories, Settings
├── hooks/           # useTasks, useCategories, usePomodoro
├── contexts/        # AuthContext
├── services/        # auth, tasks, categories, pomodoro
├── types/           # TypeScript types
├── utils/           # Helpers (date, cx, etc.)
└── lib/             # Supabase client
```

---

## Funcionalidades

- ✅ Autenticação completa (login, cadastro, recuperação de senha)
- ✅ CRUD de tarefas com prioridade, status, vencimento e categoria
- ✅ Filtros e busca de tarefas
- ✅ Categorias de projetos com cores personalizadas
- ✅ Timer Pomodoro (foco, pausa curta, pausa longa)
- ✅ Dashboard com estatísticas e progresso
- ✅ Configurações de perfil e senha
- ✅ Row Level Security no Supabase (dados isolados por usuário)

---

## Fluxo Vibe Coding

Este projeto foi construído seguindo o fluxo:

```
Prompting → Geração → Revisão → Testes → Deploy
```

Baseado na apresentação **FocusFlow Vibe Coding** por  
Lucas Cantarelli Lustosa & Lucas de Oliveira Lima @ UFPE
