// ─────────────────────────────────────────────────────────────
// middleware/validate.js — Validation stricte des entrées (Zod)
// ─────────────────────────────────────────────────────────────
const { z } = require('zod');

const validateBody = (schema) => (req, res, next) => {
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({
      error: 'Données invalides',
      details: parsed.error.issues.map((issue) => ({
        path: issue.path.join('.'),
        message: issue.message,
      })),
    });
  }
  req.body = parsed.data;
  return next();
};

const validateParams = (schema) => (req, res, next) => {
  const parsed = schema.safeParse(req.params);
  if (!parsed.success) {
    return res.status(400).json({
      error: 'Paramètres invalides',
    });
  }
  req.params = parsed.data;
  return next();
};

// ── Schémas Auth ─────────────────────────────────────────────
const registerSchema = z.object({
  email: z.string().trim().email('Email invalide').max(254),
  password: z.string().min(8, 'Minimum 8 caractères requis').max(128),
  name: z.string().trim().min(1).max(100).optional(),
});

const loginSchema = z.object({
  email: z.string().trim().email('Email invalide').max(254),
  password: z.string().min(1, 'Mot de passe requis').max(128),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(10).max(2048),
});

const logoutSchema = z.object({
  refreshToken: z.string().min(10).max(2048).optional(),
});

// ── Schémas Objectifs ────────────────────────────────────────
const safeIdRegex = /^[a-zA-Z0-9_-]+$/;

const stepSchema = z.object({
  id: z.string().max(100).optional(),
  title: z.string().trim().min(1).max(300),
  description: z.string().max(2000).optional().default(''),
  label: z.string().max(100).nullable().optional(),
  status: z.enum(['completed', 'current', 'locked', 'reward', 'final_goal']).optional().default('locked'),
  isLeft: z.boolean().optional().default(false),
});

const syncGoalSchema = z.object({
  goal: z.object({
    id: z.string().trim().min(1).max(100).regex(safeIdRegex, 'ID objectif invalide').optional(),
    title: z.string().trim().min(1).max(300),
    subtitle: z.string().max(1000).optional().default(''),
    status: z.enum(['en_cours', 'complete', 'pause']).optional().default('en_cours'),
    progress: z.number().min(0).max(1).optional().default(0.2),
    stepsCompleted: z.number().int().min(0).max(100).optional().default(1),
    stepsTotal: z.number().int().min(1).max(100).optional().default(5),
    xpReward: z.number().int().min(0).max(2000).optional().default(150),
    isMain: z.boolean().optional().default(false),
  }),
  steps: z.array(stepSchema).max(50).optional(),
});

const goalIdParamsSchema = z.object({
  id: z.string().trim().min(1).max(100).regex(safeIdRegex, 'ID objectif invalide'),
});

// ── Schéma Utilisateur ───────────────────────────────────────
const syncUserSchema = z.object({
  streakDays: z.number().int().min(0).max(10000).optional(),
  bestStreakDays: z.number().int().min(0).max(10000).optional(),
  xpPoints: z.number().int().min(0).max(10000000).optional(),
  level: z.number().int().min(1).max(10000).optional(),
});

// ── Schémas IA (anti-injection de rôle system) ───────────────
const aiMessageSchema = z.object({
  role: z.enum(['user', 'assistant']),
  content: z.string().trim().min(1).max(4000),
});

const mentorQuestionSchema = z.object({
  messages: z.array(aiMessageSchema).max(30).optional().default([]),
  userMessage: z.string().trim().min(1).max(4000).optional(),
  language: z.enum(['fr', 'en']).optional().default('fr'),
});

const reformulateSmartSchema = z.object({
  messages: z.array(aiMessageSchema).max(30).optional().default([]),
  rawGoal: z.string().trim().max(1000).optional().default(''),
  language: z.enum(['fr', 'en']).optional().default('fr'),
});

// ── Schéma Webhook RevenueCat ────────────────────────────────
const revenueCatWebhookSchema = z.object({
  event: z.object({
    app_user_id: z.string().trim().min(1).max(200).optional(),
    type: z.string().trim().min(1).max(100),
    product_id: z.string().trim().max(100).optional(),
    store: z.string().trim().max(50).optional(),
  }),
});

module.exports = {
  validateBody,
  validateParams,
  registerSchema,
  loginSchema,
  refreshSchema,
  logoutSchema,
  syncGoalSchema,
  goalIdParamsSchema,
  syncUserSchema,
  mentorQuestionSchema,
  reformulateSmartSchema,
  revenueCatWebhookSchema,
};
