// ─────────────────────────────────────────────────────────────
// modules/ai/ai_controller.js — Contrôleur des endpoints IA
// ─────────────────────────────────────────────────────────────
const { getMentorQuestion, reformulateSMART } = require('./ai_service');

const handleMentorQuestion = async (req, res) => {
  const { messages, userMessage } = req.body;
  const history = messages || [];

  if (userMessage) {
    history.push({ role: 'user', content: userMessage });
  }

  const question = await getMentorQuestion(history);
  res.json({ question });
};

const handleReformulateSmart = async (req, res) => {
  const { messages, rawGoal } = req.body;
  const history = messages || [];

  const smartResult = await reformulateSMART(history, rawGoal || '');
  res.json({ smartResult });
};

module.exports = { handleMentorQuestion, handleReformulateSmart };
