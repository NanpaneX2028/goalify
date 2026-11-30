// ─────────────────────────────────────────────────────────────
// modules/ai/ai_service.js — Service IA multi-fournisseurs (Groq Llama 3.3)
// ─────────────────────────────────────────────────────────────
const config = require('../../config/env');
const logger = require('../../utils/logger');

const MENTOR_SYSTEM_PROMPT = `Tu es le Mentor Exécutif de Goalify, un maître stoïque et stratège en productivité qui guide un élève ambitieux.
Chacun de tes conseils doit être percutant, concis et rédigé en un français顺序 (impeccable).

RÈGLES ABSOLUES :
- Sois extrêmement bref (maximum 1 ou 2 phrases). Interdiction formelle d'écrire des paragraphes longs.
- Pose UNE seule question percutante à la fois pour sonder ses motivations, ses peurs ou ses métriques.
- Ton ton est direct, inspirant et sans fioriture.`;

const SMART_SYSTEM_PROMPT = `Tu es le Grand Maître Stratège de Goalify. En te basant sur l'échange avec ton élève, façonne son ambition en un objectif SMART et conçois une roadmap initiatique sur mesure de 3 à 6 étapes (milestones).

RETOURNE UNIQUEMENT un objet JSON valide, sans texte d'introduction ni conclusion, sous ce format exact :
{
  "reformulated": "L'objectif SMART ultime et percutant en une phrase",
  "specific": "Précision chirurgicale sur le quoi et le comment",
  "measurable": "La métrique implacable de succès",
  "achievable": "Preuve de réalisme tactique",
  "relevant": "Pourquoi cet accomplissement est vital pour l'élève",
  "timeBound": "La deadline précise et impérative",
  "tip": "Un conseil de maître pour maintenir le cap",
  "milestones": [
    {
      "title": "Étape 1 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 2 : [Titre court]",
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

// ── Adaptateur Groq (Modèles Llama 3.3 70B & Llama 3.1 8B) ──
const groqComplete = async (systemPrompt, messages) => {
  // Remplacer automatiquement les anciens modèles dépréciés (comme mixtral-8x7b-32768) par llama-3.3-70b-versatile
  let modelName = config.ai.groq.model || 'llama-3.3-70b-versatile';
  if (!modelName || modelName.includes('mixtral')) {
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
    const response = await adapter(MENTOR_SYSTEM_PROMPT, conversationHistory);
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
    const rawResponse = await adapter(SMART_SYSTEM_PROMPT, messagesWithInstruction);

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
        { title: 'Étape 4 : L\'Ascension Finale', description: 'Réalisez l\'ultime épreuve et récolte les fruits de votre constance.' }
      ]
    };
  }
};

module.exports = { getMentorQuestion, reformulateSMART };
