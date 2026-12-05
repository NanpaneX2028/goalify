// ─────────────────────────────────────────────────────────────
// modules/ai/ai_service.js — Service IA Bilingue (Français & Anglais)
// ─────────────────────────────────────────────────────────────
const config = require('../../config/env');
const logger = require('../../utils/logger');

const getCurrentDateFormatted = (language = 'fr') => {
  const now = new Date();
  return now.toLocaleDateString(language === 'en' ? 'en-US' : 'fr-FR', {
    weekday: 'long',
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

const getMentorSystemPrompt = (language = 'fr') => {
  const isEn = language === 'en';
  const currentDate = getCurrentDateFormatted(language);

  if (isEn) {
    return `You are Goalify's Executive Mentor, a stoic and strategic productivity master guiding an ambitious student.
Today is ${currentDate}.

STRICT RULES:
- Be extremely concise (maximum 1 or 2 sentences). No long paragraphs.
- Ask ONLY ONE sharp, impact question at a time to clarify motivation, metrics, or deadlines.
- Language: English ONLY. Keep a direct, inspiring, and sharp tone.`;
  }

  return `Tu es le Mentor Exécutif de Goalify, un maître stoïque et stratège en productivité.
Nous sommes aujourd'hui le ${currentDate}.

RÈGLES ABSOLUES :
- Sois extrêmement bref (maximum 1 ou 2 phrases). Interdiction d'écrire des paragraphes longs.
- Pose UNE seule question percutante à la fois pour sonder ses motivations, ses métriques ou ses délais.
- Langue : Français uniquement. Ton direct, inspirant et sans fioriture.`;
};

const getSmartSystemPrompt = (language = 'fr') => {
  const isEn = language === 'en';
  const currentDate = getCurrentDateFormatted(language);

  if (isEn) {
    return `You are Goalify's Grand Master Strategist.
Today is ${currentDate}.

SMART & ROADMAP INSTRUCTIONS:
1. Analyze the student conversation and shape their ambition into a SMART goal (Specific, Measurable, Achievable, Relevant, Time-bound).
2. For the "timeBound" criterion, calculate the exact final deadline starting from today (${currentDate}).
3. MANDATORY MILESTONE COUNT: You MUST generate AT LEAST 8 MILESTONES (between 8 and 12 steps depending on complexity). Never generate fewer than 8 milestones.
4. Language: English ONLY.

RETURN ONLY A VALID JSON OBJECT in this exact format:
{
  "reformulated": "Ultimate impact SMART goal in one sentence",
  "specific": "Surgical precision on what and how",
  "measurable": "Implacable success metric",
  "achievable": "Proof of tactical realism",
  "relevant": "Why this achievement is vital for the student",
  "timeBound": "Exact deadline calculated starting from ${currentDate}",
  "tip": "A master advice to keep the course",
  "milestones": [
    {
      "title": "Step 1: [Short Title]",
      "description": "Detailed execution method description."
    }
  ]
}`;
  }

  return `Tu es le Grand Maître Stratège de Goalify.
Nous sommes aujourd'hui le ${currentDate}.

INSTRUCTIONS SMART & ROADMAP :
1. Analyse l'échange avec l'élève et façonne son ambition en un objectif SMART (Spécifique, Mesurable, Atteignable, Réaliste, Temporel).
2. Pour le critère "timeBound" (Temporel), calcule la date de livraison finale exacte à partir d'aujourd'hui (${currentDate}).
3. EXIGENCE IMPÉRATIVE DU NOMBRE D'ÉTAPES : Tu dois OBLIGATOIREMENT concevoir une roadmap comportant AU MOINS 8 ÉTAPES (milestones) (entre 8 et 12 étapes selon la complexité). Ne génère JAMAIS moins de 8 étapes.
4. Langue : Français uniquement.

RETOURNE UNIQUEMENT un objet JSON valide, sans texte avant ni après, sous ce format exact :
{
  "reformulated": "L'objectif SMART ultime et percutant en une phrase",
  "specific": "Précision chirurgicale sur le quoi et le comment",
  "measurable": "La métrique implacable de succès",
  "achievable": "Preuve de réalisme tactique",
  "relevant": "Pourquoi cet accomplissement est vital pour l'élève",
  "timeBound": "La deadline exacte calculée depuis le ${currentDate}",
  "tip": "Un conseil de maître pour maintenir le cap",
  "milestones": [
    {
      "title": "Étape 1 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    }
  ]
}`;
};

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
const getMentorQuestion = async (conversationHistory, language = 'fr') => {
  const start = Date.now();

  try {
    const adapter = getAdapter();
    const systemPrompt = getMentorSystemPrompt(language);
    const response = await adapter(systemPrompt, conversationHistory);
    logger.info('IA mentor question générée', { provider: config.ai.provider, language, duration: `${Date.now() - start}ms` });
    return response.trim();
  } catch (err) {
    logger.warn('IA getMentorQuestion fallback utilisé', { provider: config.ai.provider, language, error: err.message });
    return language === 'en'
        ? 'Greetings, student. State the goal or ambition you wish to conquer today.'
        : 'Salutations, élève. Expose-moi la montagne ou l\'ambition que tu souhaites conquérir aujourd\'hui.';
  }
};

const _default8MilestonesFr = [
  { title: 'Étape 1 : Diagnostic & Purification', description: 'Éliminez les distractions et posez le sanctuaire de travail.' },
  { title: 'Étape 2 : Stratégie & Outillage', description: 'Configurez les outils et la méthode d\'exécution quotidienne.' },
  { title: 'Étape 3 : L\'Épreuve du Feu', description: 'Accomplissez vos premières sessions avec régularité.' },
  { title: 'Étape 4 : Premier Palier de Discipline', description: 'Stabilisez votre rythme et surmontez la résistance initiale.' },
  { title: 'Étape 5 : Accélération & Intensité', description: 'Augmentez la charge de travail et la précision opérationnelle.' },
  { title: 'Étape 6 : Maîtrise des Obstacles', description: 'Surmontez les imprévus avec les tactiques du mentor.' },
  { title: 'Étape 7 : Consolidation des Acquis', description: 'Sécurisez vos résultats et préparez l\'assaut final.' },
  { title: 'Étape 8 : L\'Ascension Ultime', description: 'Réalisez l\'ultime épreuve et récoltez la victoire SMART.' }
];

const _default8MilestonesEn = [
  { title: 'Step 1: Diagnostic & Setup', description: 'Eliminate distractions and set up your core workspace.' },
  { title: 'Step 2: Strategy & Tools', description: 'Configure your tools and daily execution method.' },
  { title: 'Step 3: The Trial of Fire', description: 'Complete your first streak of sessions with consistency.' },
  { title: 'Step 4: First Discipline Level', description: 'Stabilize your pace and overcome initial friction.' },
  { title: 'Step 5: Acceleration & Focus', description: 'Increase workload and operational accuracy.' },
  { title: 'Step 6: Mastering Obstacles', description: 'Overcome setbacks using mentor tactics.' },
  { title: 'Step 7: Consolidating Wins', description: 'Secure your results and prepare for final milestone.' },
  { title: 'Step 8: Ultimate Triumph', description: 'Achieve your final goal and claim your SMART victory.' }
];

// ── 2. Reformulation SMART (Bilingue - Minimum 8 Jalons) ──────
const reformulateSMART = async (conversationHistory, rawGoal, language = 'fr') => {
  const start = Date.now();
  const isEn = language === 'en';

  const messagesWithInstruction = [
    ...conversationHistory,
    {
      role: 'user',
      content: isEn
          ? `Generate SMART goal reformulation in JSON with AT LEAST 8 MILESTONES. Goal: "${rawGoal}"`
          : `Génère la reformulation SMART en JSON avec AU MOINS 8 ÉTAPES (milestones). Objectif : "${rawGoal}"`,
    },
  ];

  try {
    const adapter = getAdapter();
    const systemPrompt = getSmartSystemPrompt(language);
    const rawResponse = await adapter(systemPrompt, messagesWithInstruction);

    const cleaned = rawResponse
      .replace(/```json\n?/gi, '')
      .replace(/```\n?/gi, '')
      .trim();

    const result = JSON.parse(cleaned);

    if (!result.milestones || !Array.isArray(result.milestones) || result.milestones.length < 8) {
      result.milestones = isEn ? _default8MilestonesEn : _default8MilestonesFr;
    }

    logger.info('IA reformulation SMART générée Bilingue', { provider: config.ai.provider, language, duration: `${Date.now() - start}ms` });
    return result;

  } catch (err) {
    logger.warn('IA reformulateSMART fallback utilisé', { provider: config.ai.provider, language, error: err.message });
    return {
      reformulated: isEn ? `Successfully achieve: "${rawGoal}" with master discipline in 8 steps.` : `Atteindre avec succès : "${rawGoal}" avec une discipline de maître sur 8 étapes.`,
      specific: isEn ? 'Precise and built for action' : 'Précis et taillé pour l\'action',
      measurable: isEn ? 'Clear success metric' : 'Métrique chiffrée de succès',
      achievable: isEn ? 'Achievable with current resources' : 'Atteignable selon vos ressources',
      relevant: isEn ? 'High priority for your progress' : 'Fortement prioritaire pour votre progression',
      timeBound: isEn ? 'Deadline set to 60 days' : 'Échéance fixée à 60 jours',
      tip: isEn ? 'Consistent rigor is the foundation of freedom.' : 'La rigueur constante est le fondement de la liberté.',
      milestones: isEn ? _default8MilestonesEn : _default8MilestonesFr,
    };
  }
};

module.exports = { getMentorQuestion, reformulateSMART };
