import express, { type ErrorRequestHandler } from "express"
import { authRouter } from "./routes/auth.js";

import cookieParser from "cookie-parser";
import { Prisma } from "../generated/prisma/client.js";

export const app = express()
const PORT = 3000;

app.use(express.json());
app.use(cookieParser());

app.listen(PORT, () => {
    console.log("Server running on http://localhost:3000");
  });

app.use("/auth", authRouter);

const uniqueUserErrorHandler: ErrorRequestHandler = (err, _req, res, _next) => {
  if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === "P2002") {
    return res.status(409).json({ error: "Already exists" });
  }

  console.error(err);
  res.status(500).json({ error: "Something went wrong" });
};
app.use(uniqueUserErrorHandler);