# Personal Marketer Agent 🚀

AI-powered content generation system for creating strategic, high-quality articles for C-level executives.

## 🌟 Features

- **Multi-Persona Support**: Manage multiple author personas with custom profiles
- **Audience Targeting**: Define and target specific audience profiles
- **Template System**: Use strategic templates (Comparative Analysis, Procedural Guide, Strategic Insight, Architectural Deep Dive)
- **Memory System**: Leverage writing philosophy and mental models for consistent quality
- **AI-Powered Generation**: Uses Google Gemini or OpenAI for content generation
- **Interactive Refinement**: Chat with AI to refine and improve generated articles
- **Supabase Integration**: Store custom personas, templates, and audience profiles

## 🛠️ Tech Stack

- **Frontend**: Next.js 14, React 18, TypeScript, Tailwind CSS
- **Backend**: Next.js API Routes, Supabase
- **AI**: Google Gemini API / OpenAI API
- **Database**: Supabase (PostgreSQL)

## 📋 Prerequisites

- Node.js 18+ and npm
- Supabase account
- Google Gemini API key or OpenAI API key

## 🚀 Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/your-username/personal-marketer-agent.git
cd personal-marketer-agent
```

### 2. Install dependencies

```bash
cd web-app
npm install
```

### 3. Set up environment variables

Copy `.env.example` to `.env` and fill in your credentials:

```bash
cp .env.example .env
```

Edit `.env` with your actual values:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
GEMINI_API_KEY=your_gemini_api_key
AI_PROVIDER=gemini
```

### 4. Set up Supabase database

Run the SQL schema in your Supabase project:

```bash
# Copy the content from web-app/supabase-schema.sql
# and run it in Supabase SQL Editor
```

### 5. Run the development server

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

## 📦 Project Structure

```
personal-marketer-agent/
├── web-app/                 # Next.js web application
│   ├── app/                # App router pages
│   ├── components/         # React components
│   ├── lib/               # Utility functions
│   └── public/            # Static assets
├── project/               # Content projects
│   ├── jon/              # Author: Jon
│   │   ├── personas/     # Personas and audience profiles
│   │   └── memory.md     # Author-specific memory
│   └── anderson/         # Author: Anderson
├── templates/            # Article templates
├── workflows/           # Content workflows
└── memory.md           # Global writing philosophy

```

## 🌐 Deploy to Vercel

### Option 1: Deploy via Vercel Dashboard

1. Push your code to GitHub
2. Go to [vercel.com](https://vercel.com)
3. Click "Import Project"
4. Select your GitHub repository
5. Configure:
   - **Framework Preset**: Next.js
   - **Root Directory**: `web-app`
   - **Build Command**: `npm run build`
   - **Output Directory**: `.next`
6. Add environment variables in Vercel dashboard
7. Click "Deploy"

### Option 2: Deploy via Vercel CLI

```bash
cd web-app
npm install -g vercel
vercel login
vercel --prod
```

## 🔑 Environment Variables for Vercel

Add these in Vercel Dashboard → Settings → Environment Variables:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `GEMINI_API_KEY` (or `OPENAI_API_KEY`)
- `AI_PROVIDER` (gemini or openai)

## 📖 Usage

1. **Select Project & Author**: Choose "blog articles" and an author (jon/anderson)
2. **Configure Draft**:
   - Select or add personas
   - Choose audience profile
   - Select template
   - Paste reference text
   - (Optional) Enable Memory for writing guidance
3. **Generate**: Click "Generate Article"
4. **Refine**: Use the chat interface to refine the article

## 🧠 Memory System

The Memory system contains:
- Mental Models (Curse of Knowledge, Cognitive Load Theory, Pyramid Principle)
- Content Ecosystem principles
- Strategic template guidelines
- C-Level writing best practices

Enable it to ensure consistent, high-quality output aligned with your writing philosophy.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

MIT License - feel free to use this project for your own purposes.

## 🆘 Support

For issues or questions, please open an issue on GitHub.

---

Built with ❤️ using Next.js, Supabase, and AI
