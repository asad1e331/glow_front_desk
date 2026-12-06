// Tiny zero-dependency REST server for Glow Beauty Salon front desk (SAMPLE DATA ONLY).
// Run: node server/server.js   (default port 3000, override with PORT=4000)
const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 3000;
const DATA_DIR = path.join(__dirname, "data");
const STAFF_FILE = path.join(DATA_DIR, "staff.json");
const ATT_FILE = path.join(DATA_DIR, "attendance.json");

const readJson = (file) => JSON.parse(fs.readFileSync(file, "utf8"));
const writeJson = (file, data) => fs.writeFileSync(file, JSON.stringify(data, null, 2));

function send(res, status, body) {
  res.writeHead(status, {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
  });
  res.end(JSON.stringify(body));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", (c) => {
      raw += c;
      if (raw.length > 1e5) reject(new Error("payload too large"));
    });
    req.on("end", () => {
      try {
        resolve(raw ? JSON.parse(raw) : {});
      } catch (e) {
        reject(new Error("invalid JSON"));
      }
    });
  });
}

const pad = (n) => String(n).padStart(2, "0");
const today = () => {
  const d = new Date();
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
};
const nowHm = () => {
  const d = new Date();
  return `${pad(d.getHours())}:${pad(d.getMinutes())}`;
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const p = url.pathname.replace(/\/+$/, "") || "/";

  if (req.method === "OPTIONS") return send(res, 204, {});

  try {
    // GET /staff
    if (req.method === "GET" && p === "/staff") {
      return send(res, 200, readJson(STAFF_FILE));
    }

    // GET /attendance?date=YYYY-MM-DD
    if (req.method === "GET" && p === "/attendance") {
      const date = url.searchParams.get("date");
      if (!date || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
        return send(res, 400, { error: "query param 'date' required, format YYYY-MM-DD" });
      }
      return send(res, 200, readJson(ATT_FILE).filter((r) => r.date === date));
    }

    // POST /attendance/checkin  body: { staffId, date?, checkIn? }
    if (req.method === "POST" && p === "/attendance/checkin") {
      const body = await readBody(req);
      const staffId = Number(body.staffId);
      if (!Number.isInteger(staffId)) {
        return send(res, 400, { error: "staffId (integer) is required" });
      }
      if (!readJson(STAFF_FILE).some((s) => s.id === staffId)) {
        return send(res, 404, { error: `staff ${staffId} not found` });
      }
      const date = body.date || today();
      const checkIn = body.checkIn || nowHm();
      const all = readJson(ATT_FILE);
      const existing = all.find((r) => r.staffId === staffId && r.date === date);
      if (existing && existing.checkIn) {
        return send(res, 409, { error: "already checked in", record: existing });
      }
      if (existing) {
        existing.checkIn = checkIn;
        existing.status = "present";
        writeJson(ATT_FILE, all);
        return send(res, 200, existing);
      }
      const record = {
        id: all.reduce((m, r) => Math.max(m, r.id), 0) + 1,
        staffId,
        date,
        checkIn,
        checkOut: null,
        status: "present",
      };
      all.push(record);
      writeJson(ATT_FILE, all);
      return send(res, 201, record);
    }

    return send(res, 404, { error: "not found" });
  } catch (e) {
    return send(res, 400, { error: e.message });
  }
});

if (require.main === module) {
  if (!fs.existsSync(STAFF_FILE) || !fs.existsSync(ATT_FILE)) {
    console.error("Data files missing. Run: python3 tools/generate_data.py");
    process.exit(1);
  }
  server.listen(PORT, () => console.log(`Glow front desk API on http://localhost:${PORT}`));
}

module.exports = server;
