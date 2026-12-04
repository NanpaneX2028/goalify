// ─────────────────────────────────────────────────────────────
// modules/ai/ai_service.js — Service IA Multi-Fournisseurs (Minimum 8 Jalons)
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
3. EXIGENCE IMPÉRATIVE DU NOMBRE D'ÉTAPES : Tu dois OBLIGATOIREMENT concevoir une roadmap comportant AU MOINS 8 ÉTAPES (milestones) (entre 8 et 12 étapes selon la complexité). Ne génère JAMAIS moins de 8 étapes.
   - Rédige pour chaque étape un titre percutant et une méthode d'exécution tactique et précise.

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
    },
    {
      "title": "Étape 2 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 3 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 4 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 5 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 6 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 7 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 8 : [Titre court]",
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
        options: { temperature: 0.7, num_predict: 2048 },
      }),
    }
  );

  if (!response.ok) throw new Error(`Ollama erreur ${response.status}`);
  const data = await response.json();
  return data.message?.content || '';
};

// ── Adaptateur Groq (openai/gpt-oss-20b) ─────────────────
const groqComplete = async (systemPrompt, messages) => {
  const modelName = (config.ai.groq.model && !config.ai.groq.model.includes('mixtral'))
    ? config.ai.groq.model.trim()
    : 'openai/gpt-oss-20b';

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
        max_tokens: 2048,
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
        max_tokens: 2048,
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

const _default8Milestones = [
  { title: 'Étape 1 : Diagnostic & Purification', description: 'Éliminez les distractions et posez le sanctuaire de travail.' },
  { title: 'Étape 2 : Stratégie & Outillage', description: 'Configurez les outils et la méthode d\'exécution quotidienne.' },
  { title: 'Étape 3 : L\'Épreuve du Feu', description: 'Accomplissez vos 3 premières sessions consécutives sans échec.' },
  { title: 'Étape 4 : Premier Palier de Discipline', description: 'Stabilisez votre rythme et surmontez la résistance initiale.' },
  { title: 'Étape 5 : Accélération & Intensité', description: 'Augmentez la charge de travail et la précision opérationnelle.' },
  { title: 'Étape 6 : Maîtrise des Obstacles', description: 'Surmontez les imprévus avec les tactiques du mentor.' },
  { title: 'Étape 7 : Consolidation des Acquis', description: 'Sécurisez vos résultats et préparez l\'assaut final.' },
  { title: 'Étape 8 : L\'Ascension Ultime', description: 'Réalisez l\'ultime épreuve et récoltez la victoire SMART.' }
];

// ── 2. Reformulation SMART (Minimum 8 Jalons) ───────────────
const reformulateSMART = async (conversationHistory, rawGoal) => {
  const start = Date.now();

  const messagesWithInstruction = [
    ...conversationHistory,
    {
      role: 'user',
      content: `Génère la reformulation SMART en JSON avec AU MOINS 8 ÉTAPES (milestones). Objectif : "${rawGoal}"`,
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

    if (!result.milestones || !Array.isArray(result.milestones) || result.milestones.length < 8) {
      result.milestones = _default8Milestones;
    }

    logger.info('IA reformulation SMART générée (8+ jalons)', { provider: config.ai.provider, duration: `${Date.now() - start}ms` });
    return result;

  } catch (err) {
    logger.warn('IA reformulateSMART fallback utilisé', { provider: config.ai.provider, error: err.message });
    return {
      reformulated: `Atteindre avec succès : "${rawGoal}" avec une discipline de maître sur 8 étapes.`,
      specific: 'Précis et taillé pour l\'action',
      measurable: 'Métrique chiffrée de succès',
      achievable: 'Atteignable selon vos ressources',
      relevant: 'Fortement prioritaire pour votre progression',
      timeBound: 'Échéance fixée à 60 jours',
      tip: 'La rigueur constante est le secret des grands accomplissements.',
      milestones: _default8Milestones,
    };
  }
};

module.exports = { getMentorQuestion, reformulateSMART };
