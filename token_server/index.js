require('dotenv').config();
const express = require('express');
const jwt = require('jsonwebtoken');
const cors = require('cors');
const fetch = require('node-fetch');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;
const HMS_ACCESS_KEY = process.env.HMS_ACCESS_KEY;
const HMS_SECRET = process.env.HMS_SECRET;
const HMS_APP_ID = process.env.HMS_APP_ID; // from the HMS_ACCESS_KEY prefix

// GET /token?userId=&role=&roomId=
// Returns { token: "..." }
app.get('/token', async (req, res) => {
  const { userId, role, roomId } = req.query;
  if (!userId || !role) {
    return res.status(400).json({ error: 'userId and role are required' });
  }

  if (!HMS_ACCESS_KEY || !HMS_SECRET) {
    return res.status(500).json({ error: 'HMS credentials not configured' });
  }

  try {
    const payload = {
      access_key: HMS_ACCESS_KEY,
      room_id: roomId || '',
      user_id: userId,
      role: role,
      type: 'app',
      version: 2,
      iat: Math.floor(Date.now() / 1000),
      nbf: Math.floor(Date.now() / 1000),
    };

    const token = jwt.sign(payload, HMS_SECRET, {
      algorithm: 'HS256',
      expiresIn: '24h',
      jwtid: `${userId}-${Date.now()}`,
    });

    console.log(`[TOKEN] Generated for userId=${userId} role=${role} roomId=${roomId}`);
    res.json({ token });
  } catch (err) {
    console.error('[TOKEN] Error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// POST /room { name: string }
// Creates a 100ms room via Management API, returns { roomId }
app.post('/room', async (req, res) => {
  const { name } = req.body;
  if (!name) return res.status(400).json({ error: 'name is required' });

  if (!HMS_ACCESS_KEY || !HMS_SECRET) {
    return res.status(500).json({ error: 'HMS credentials not configured' });
  }

  try {
    // Generate management token
    const mgmtPayload = {
      access_key: HMS_ACCESS_KEY,
      type: 'management',
      version: 2,
      iat: Math.floor(Date.now() / 1000),
      nbf: Math.floor(Date.now() / 1000),
    };
    const mgmtToken = jwt.sign(mgmtPayload, HMS_SECRET, {
      algorithm: 'HS256',
      expiresIn: '24h',
      jwtid: `mgmt-${Date.now()}`,
    });

    const response = await fetch('https://api.100ms.live/v2/rooms', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${mgmtToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        name: name.toLowerCase().replace(/[^a-z0-9-]/g, '-').substring(0, 64),
        description: 'WTF Gyms session room',
        template_id: process.env.HMS_TEMPLATE_ID || '',
      }),
    });

    if (!response.ok) {
      const errBody = await response.text();
      console.error('[ROOM] 100ms API error:', response.status, errBody);
      return res.status(response.status).json({ error: errBody });
    }

    const data = await response.json();
    console.log(`[ROOM] Created roomId=${data.id} name=${name}`);
    res.json({ roomId: data.id, roomName: data.name });
  } catch (err) {
    console.error('[ROOM] Error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    hmsConfigured: !!(HMS_ACCESS_KEY && HMS_SECRET),
    timestamp: new Date().toISOString(),
  });
});

app.listen(PORT, () => {
  console.log(`[SERVER] Token server running on http://localhost:${PORT}`);
  console.log(`[SERVER] HMS configured: ${!!(HMS_ACCESS_KEY && HMS_SECRET)}`);
});
