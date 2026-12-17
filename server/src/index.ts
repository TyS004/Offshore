import express from "express";
import { app } from "./app.js";

const PORT = 3000;

app.get("/", (req, res) => {
    res.json({ok : true});
});
