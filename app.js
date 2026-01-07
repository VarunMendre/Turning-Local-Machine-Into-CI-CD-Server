import "dotenv/config";
import express from "express";
import { spawn } from "child_process";
import { gitHubWebhook } from "./webhookSignature.js";


const app = express();
const PORT = 5000;

app.use(express.json());

app.post("/github-webhook", gitHubWebhook, (req, res, next) => {
  let repository;

  if (req.body.repository.name === "Personal-Cloud-Drive-Frontend") {
    repository = "frontend";
  } else if (req.body.repository.name === "Personal-Cloud-Drive-Backend-PM2") {
    repository = "backend";
  } else {
    return res
      .status(200)
      .json({ message: "Unknown repository, skipping deploy" });
  }

  console.log("Deploying:", repository);

  const bashChildProcess = spawn("bash", [
    `./deploy-${repository}.sh`,
  ]);

  bashChildProcess.stdout.on("data", (data) => {
    process.stdout.write(data);
  });

  bashChildProcess.on("close", (code) => {
    if (!code) {
      console.log(`We get exit code as : ${code}`);
      console.log("Script executed Successfully");
    } else {
      console.log("Script failed..");
    }
  });

  bashChildProcess.stderr.on("data", (data) => {
    process.stderr.write(data);
  });

  bashChildProcess.on("error", (err) => {
    console.log("error while swapping the process");
    console.log(err);
  });
});
// Testing rotes for AWS EC2
app.get("/", (req, res) => {
  res.json({ message: "Backend is Live from AWS" });
});

app.listen(PORT, async () => {
  console.log(`Server Started on port ${PORT}`);
});
