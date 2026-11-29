// ─────────────────────────────────────────────────────────────
// modules/ai/ai_service.js — Service IA multi-fournisseurs
//
// C'est le fichier le plus important de la session.
// Il abstrait complètement le fournisseur IA derrière une
// interface unique — le reste de l'app ne sait pas si on
// utilise Ollama, Groq ou Claude.
//
// Fournisseurs supportés :
//   ollama  → dev local (Mistral sur ta machine, 100% gratuit)
//   groq    → production MVP (Mixtral, gratuit avec limites)
//   claude  → production scale (payant, meilleure qualité)
//
// Pour switcher : changer AI_PROVIDER dans .env
// ─────────────────────────────────────────────────────────────
const config = require('../../config/env');
const logger = require('../../utils/logger');

// ── Prompts système ────────────────────────────────────────
// Définis une seule fois ici, utilisés par tous les fournisseurs.
// Le même prompt fonctionne avec Mistral, Mixtral et Claude.

const MENTOR_SYSTEM_PROMPT = `Tu es le Mentor Exécutif SMART de Goalify.
Ton rôle : aider l'utilisateur à clarifier son objectif par un dialogue naturel.

RÈGLES STRICTES :
- Pose UNE seule question à la fois, courte et précise
- Ton ton : bienveillant, direct, professionnel
- Langue : français uniquement
- Maximum 2 échanges avant de proposer la reformulation SMART
- Si l'objectif est clair après 2 échanges, termine par "Parfait, je reformule !"

PREMIÈRE QUESTION : demande le défi prioritaire ou l'ambition centrale du trimestre.
QUESTIONS SUIVANTES : clarifie le "quoi" précis, le "combien", le "quand".`;

const SMART_SYSTEM_PROMPT = `Tu es un expert en méthode SMART.
Reformule l'objectif en JSON valide UNIQUEMENT. Aucun texte avant ou après.

FORMAT EXACT :
{
  "reformulated": "L'objectif SMART complet en une phrase",
  "specific": "Critère Spécifique en 5-8 mots",
  "measurable": "Critère Mesurable en 5-8 mots",
  "achievable": "Critère Atteignable en 5-8 mots",
  "relevant": "Critère Relevant en 5-8 mots",
  "timeBound": "Critère Temporel en 5-8 mots",
  "tip": "Conseil motivant personnalisé en une ligne"
}

Langue : français uniquement. JSON pur, pas de markdown.`;


// ═══════════════════════════════════════════════════════════
// FOURNISSEURS — Un adaptateur par fournisseur
// Chaque adaptateur expose la même interface :
//   complete(systemPrompt, messages) → string
// ═══════════════════════════════════════════════════════════

// ── Ollama (dev local) ─────────────────────────────────────
// Ollama expose une API REST locale sur le port 11434.
// Compatible avec le format OpenAI — messages[] identiques.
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
        stream: false,  // On veut la réponse complète, pas en streaming
        options: {
          temperature: 0.7,  // Créativité modérée
          num_predict: 1024, // Max tokens de réponse
        },
      }),
    }
  );

  if (!response.ok) {
    throw new Error(`Ollama erreur ${response.status}`);
  }

  const data = await response.json();
  return data.message?.content || '';
};

// ── Groq (production gratuite) ─────────────────────────────
// Groq utilise l'API compatible OpenAI.
// Avantage : réponses en <1 seconde grâce aux puces LPU.
// Limite gratuite : 30 req/min, 14 400 req/jour.
const groqComplete = async (systemPrompt, messages) => {
  const response = await fetch(
    'https://api.groq.com/openai/v1/chat/completions',
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${config.ai.groq.apiKey}`,
      },
      body: JSON.stringify({
        model: config.ai.groq.model,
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
    const error = await response.json().catch(() => ({}));
    throw new Error(`Groq erreur ${response.status}: ${error.error?.message}`);
  }

  const data = await response.json();
  return data.choices?.[0]?.message?.content || '';
};

// ── Claude (production scale) ──────────────────────────────
// Format légèrement différent des deux autres :
// le system prompt est un paramètre séparé (pas dans messages[]).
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

  if (!response.ok) {
    throw new Error(`Claude erreur ${response.status}`);
  }

  const data = await response.json();
  return data.content?.[0]?.text || '';
};


// ═══════════════════════════════════════════════════════════
// INTERFACE PUBLIQUE
// Le reste de l'app utilise SEULEMENT ces deux fonctions.
// Le fournisseur est sélectionné automatiquement depuis .env.
// ═══════════════════════════════════════════════════════════

// Sélectionne le bon adaptateur selon la config
const getAdapter = () => {
  switch (config.ai.provider) {
    case 'ollama':  return ollamaComplete;
    case 'groq':    return groqComplete;
    case 'claude':  return claudeComplete;
    default:
      throw new Error(`Fournisseur IA inconnu: ${config.ai.provider}`);
  }
};

// ── 1. Question de clarification du mentor ─────────────────
const getMentorQuestion = async (conversationHistory) => {
  const start = Date.now();

  try {
    const adapter = getAdapter();
    const response = await adapter(MENTOR_SYSTEM_PROMPT, conversationHistory);

    logger.info('IA mentor question générée', {
      provider: config.ai.provider,
      duration: `${Date.now() - start}ms`,
      // Pas de contenu dans les logs — peut contenir des données perso
    });

    return response.trim();

  } catch (err) {
    logger.error('Erreur IA getMentorQuestion', {
      provider: config.ai.provider,
      error: err.message,
    });
    throw err;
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

    // Nettoyage du JSON — certains modèles ajoutent des backticks
    const cleaned = rawResponse
      .replace(/```json\n?/gi, '')
      .replace(/```\n?/gi, '')
      .trim();

    const result = JSON.parse(cleaned);

    // Validation que les champs requis sont présents
    const required = ['reformulated', 'specific', 'measurable',
                      'achievable', 'relevant', 'timeBound', 'tip'];
    for (const field of required) {
      if (!result[field]) {
        throw new Error(`Champ manquant dans le résultat SMART : ${field}`);
      }
    }

    logger.info('IA reformulation SMART générée', {
      provider: config.ai.provider,
      duration: `${Date.now() - start}ms`,
    });

    return result;

  } catch (err) {
    logger.error('Erreur IA reformulateSMART', {
      provider: config.ai.provider,
      error: err.message,
    });
    throw err;
  }
};

module.exports = { getMentorQuestion, reformulateSMART };
