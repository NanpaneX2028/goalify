// ─────────────────────────────────────────────────────────────
// modules/ai/ai_service.js — Service IA Multi-Fournisseurs (Horodaté & Dynamique)
// ─────────────────────────────────────────────────────────────
const config = require('../../config/env');
const logger = require('../../utils/logger');

const getCurrentDateFormatted = () => {
  const now = new Date();
  return now.toLocaleDateString('fr-FR', {
    weekday: 'long',
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

const getMentorSystemPrompt = () => `Tu es le Mentor Exécutif de Goalify, un maître stoïque et stratège en productivité.
Nous sommes aujourd'hui le ${getCurrentDateFormatted()}.

RÈGLES ABSOLUES :
- Sois extrêmement bref (maximum 1 ou 2 phrases). Interdiction d'écrire des paragraphes longs.
- Pose UNE seule question percutante à la fois pour sonder ses motivations, ses métriques ou ses délais.
- Tiens compte rigoureusement de la date actuelle (${getCurrentDateFormatted()}) pour toute référence temporelle.`;

const getSmartSystemPrompt = () => `Tu es le Grand Maître Stratège de Goalify.
Nous sommes aujourd'hui le ${getCurrentDateFormatted()}.

INSTRUCTIONS SMART & ROADMAP :
1. Analyse l'échange avec l'élève et façonne son ambition en un objectif SMART (Spécifique, Mesurable, Atteignable, Réaliste, Temporel).
2. Pour le critère "timeBound" (Temporel), calcule la date de livraison finale exacte à partir d'aujourd'hui (${getCurrentDateFormatted()}).
3. DÉCISION DU NOMBRE D'ÉTAPES : Tu es le SEUL MAÎTRE ET DÉCIDEUR du nombre d'étapes (milestones) de la roadmap.
   - Analyse la complexité et la durée de l'objectif.
   - Décide toi-même du nombre optimal d'étapes (entre 3 et 6 étapes selon l'envergure).
   - Rédige pour chaque étape un titre percutant et une méthode d'exécution concrète.

RETOURNE UNIQUEMENT un objet JSON valide, sans texte avant ni après, sous ce format exact :
{
  "reformulated": "L'objectif SMART ultime et percutant en une phrase",
  "specific": "Précision chirurgicale sur le quoi et le comment",
  "measurable": "La métrique implacable de succès",
  "achievable": "Preuve de réalisme tactique",
  "relevant": "Pourquoi cet accomplissement est vital pour l'élève",
  "timeBound": "La deadline exacte calculée depuis le ${getCurrentDateFormatted()}",
  "tip": "Un conseil de maître pour maintenir le cap",
  "milestones": [
    {
      "title": "Étape 1 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    }
  ]
}`;

// ── Adaptateur Ollama ─────────────────────────────────────
const ollamaComplete = async (systemPrompt, messages) => {
  const response = await fetch(
    `${config.ai.ollama.baseUrl}/api/chat`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        model: config.ai.ollama.model,
        messages: [
          { role: 'system', content: systemPrompt },
          ...messages,
        ],
        stream: false,
        options: { temperature: 0.7, num_predict: 1024 },
      }),
    }
  );

  if (!response.ok) throw new Error(`Ollama erreur ${response.status}`);
  const data = await response.json();
  return data.message?.content || '';
};

// ── Adaptateur Groq (Llama 3.3 70B) ───────────────────────
const groqComplete = async (systemPrompt, messages) => {
  let modelName = config.ai.groq.model || 'llama-3.3-70b-versatile';
  if (!modelName || modelName.includes('gpt') || modelName.includes('mixtral')) {
    modelName = 'llama-3.3-70b-versatile';
  }

  const response = await fetch(
    'https://api.groq.com/openai/v1/chat/completions',
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${config.ai.groq.apiKey}`,
      },
      body: JSON.stringify({
        model: modelName,
        messages: [
          { role: 'system', content: systemPrompt },
          ...messages,
        ],
        max_tokens: 1024,
        temperature: 0.7,
      }),
    }
  );

  if (!response.ok) {
    const errorBody = await response.text().catch(() => '');
    logger.error('Groq API Error Response', { status: response.status, body: errorBody });
    throw new Error(`Groq erreur ${response.status}: ${errorBody}`);
  }

  const data = await response.json();
  return data.choices?.[0]?.message?.content || '';
};

// ── Adaptateur Claude ─────────────────────────────────────
const claudeComplete = async (systemPrompt, messages) => {
  const response = await fetch(
    'https://api.anthropic.com/v1/messages',
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': config.ai.claude.apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify({
        model: config.ai.claude.model,
        max_tokens: 1024,
        system: systemPrompt,
        messages,
      }),
    }
  );

  if (!response.ok) throw new Error(`Claude erreur ${response.status}`);
  const data = await response.json();
  return data.content?.[0]?.text || '';
};

const getAdapter = () => {
  switch (config.ai.provider) {
    case 'ollama':  return ollamaComplete;
    case 'groq':    return groqComplete;
    case 'claude':  return claudeComplete;
    default:        return groqComplete;
  }
};

// ── 1. Question de clarification du mentor ─────────────────
const getMentorQuestion = async (conversationHistory) => {
  const start = Date.now();

  try {
    const adapter = getAdapter();
    const systemPrompt = getMentorSystemPrompt();
    const response = await adapter(systemPrompt, conversationHistory);
    logger.info('IA mentor question générée', { provider: config.ai.provider, duration: `${Date.now() - start}ms` });
    return response.trim();
  } catch (err) {
    logger.warn('IA getMentorQuestion fallback utilisé', { provider: config.ai.provider, error: err.message });
    return 'Salutations, élève. Expose-moi la montagne ou l\'ambition que tu souhaites conquérir aujourd\'hui.';
  }
};

// ── 2. Reformulation SMART ─────────────────────────────────
const reformulateSMART = async (conversationHistory, rawGoal) => {
  const start = Date.now();

  const messagesWithInstruction = [
    ...conversationHistory,
    {
      role: 'user',
      content: `Génère la reformulation SMART en JSON. Objectif : "${rawGoal}"`,
    },
  ];

  try {
    const adapter = getAdapter();
    const systemPrompt = getSmartSystemPrompt();
    const rawResponse = await adapter(systemPrompt, messagesWithInstruction);

    const cleaned = rawResponse
      .replace(/```json\n?/gi, '')
      .replace(/```\n?/gi, '')
      .trim();

    const result = JSON.parse(cleaned);

    if (!result.milestones || !Array.isArray(result.milestones)) {
      result.milestones = [
        { title: 'Étape 1 : Fondation', description: 'Posez les bases inébranlables de votre projet.' },
        { title: 'Étape 2 : Exécution', description: 'Passez à l\'action avec discipline.' },
        { title: 'Étape 3 : Triomphe', description: 'Validez votre objectif atteint.' }
      ];
    }

    logger.info('IA reformulation SMART générée', { provider: config.ai.provider, duration: `${Date.now() - start}ms` });
    return result;

  } catch (err) {
    logger.warn('IA reformulateSMART fallback utilisé', { provider: config.ai.provider, error: err.message });
    return {
      reformulated: `Atteindre avec succès : "${rawGoal}" avec une discipline de maître.`,
      specific: 'Précis et taillé pour l\'action',
      measurable: 'Métrique chiffrée de succès',
      achievable: 'Atteignable selon vos ressources',
      relevant: 'Fortement prioritaire pour votre progression',
      timeBound: 'Échéance fixée à 30 jours',
      tip: 'La rigueur est le fondement de la liberté.',
      milestones: [
        { title: 'Étape 1 : Purification & Cadrage', description: 'Éliminez les distractions et définissez vos priorités.' },
        { title: 'Étape 2 : L\'Épreuve du Feu', description: 'Accomplissez vos premières sessions avec régularité.' },
        { title: 'Étape 3 : Maîtrise', description: 'Augmentez la cadence et surmontez les obstacles.' },
        { title: 'Étape 4 : L\'Ascension Finale', description: 'Réalisez l\'ultime épreuve et récoltez les fruits de votre constance.' }
      ]
    };
  }
};

module.exports = { getMentorQuestion, reformulateSMART };
