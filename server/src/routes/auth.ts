import { Router } from "express";
import argon2 from "argon2";
import jwt from "jsonwebtoken";

import { registerSchema, loginSchema } from "../schemas/auth.js";
import { db } from "../db/db.js";

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) {
  throw new Error("JWT_SECRET is not set");
}

const SEVEN_DAYS_MS = 7 * 24 * 60 * 60 * 1000;

// Shared by login and logout so the cookie is cleared with matching options
export const cookieOptions = {
  httpOnly: true,
  sameSite: "lax" as const,
  secure: process.env.NODE_ENV === "production",
};

export const authRouter = Router();

authRouter.post("/register", async (req, res) => {
  const result = registerSchema.safeParse(req.body);
  if (!result.success) {
    return res.status(400).json({ errors: result.error.issues });
  }

  const { email, password } = result.data;
  const passwordHash = await argon2.hash(password);

  // select keeps passwordHash out of the response
  const user = await db.user.create({
    data: { email, passwordHash },
    select: { id: true, email: true },
  });

  res.status(201).json(user);
});

authRouter.post("/login", async (req, res) => {
  const result = loginSchema.safeParse(req.body);
  if (!result.success) {
    return res.status(400).json({ errors: result.error.issues });
  }

  const { email, password } = result.data;

  // Same error for unknown email and wrong password
  const user = await db.user.findUnique({ where: { email } });
  if (!user || !(await argon2.verify(user.passwordHash, password))) {
    return res.status(401).json({ error: "Invalid email or password" });
  }

  const token = jwt.sign({ sub: user.id }, JWT_SECRET, { expiresIn: "7d" });
  res.cookie("token", token, { ...cookieOptions, maxAge: SEVEN_DAYS_MS });

  res.json({ id: user.id, email: user.email });
});

authRouter.post("/logout", (_req, res) => {
  res.clearCookie("token", cookieOptions);
  res.status(204).send();
});