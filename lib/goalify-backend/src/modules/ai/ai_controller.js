// ─────────────────────────────────────────────────────────────
// modules/ai/ai_controller.js — Contrôleur Bilingue IA
// ─────────────────────────────────────────────────────────────
const { getMentorQuestion, reformulateSMART } = require('./ai_service');

const handleMentorQuestion = async (req, res) => {
  const { messages, userMessage, language } = req.body;
  const history = [...(messages || [])];

  if (userMessage) {
    history.push({ role: 'user', content: userMessage });
  }

  const question = await getMentorQuestion(history, language || 'fr');
  res.json({ question });
};

const handleReformulateSmart = async (req, res) => {
  const { messages, rawGoal, language } = req.body;
  const history = [...(messages || [])];

  const smartResult = await reformulateSMART(history, rawGoal || '', language || 'fr');
  res.json({ smartResult });
};

module.exports = { handleMentorQuestion, handleReformulateSmart };
