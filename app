<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>JARVIS</title>
<style>
  *{margin:0;padding:0;box-sizing:border-box;font-family:-apple-system, Roboto, sans-serif}
  body{background:#000;color:#fff;min-height:100vh;display:flex;flex-direction:column;align-items:center;padding:20px}
  .top{width:100%;max-width:400px;display:flex;justify-content:space-between;align-items:center}
  .logo{font-size:28px;font-weight:900;letter-spacing:3px;color:#00d4ff}
  .status{font-size:12px;background:#111;padding:6px 12px;border-radius:20px;border:1px solid #222}
  .reator{width:200px;height:200px;border-radius:50%;margin:35px 0 10px;background:radial-gradient(circle,#00d4ff 0%,#0088ff 40%,#001a33 70%);display:flex;align-items:center;justify-content:center;box-shadow:0 0 60px #00d4ff;animation:pulsar 2s infinite}
  @keyframes pulsar{0%,100%{transform:scale(1)}50%{transform:scale(1.05)}}
  .reator span{font-size:48px}
  .fala{background:#111;border:1px solid #222;border-radius:15px;padding:15px;width:100%;max-width:400px;min-height:80px;text-align:center;font-size:16px;line-height:1.5}
  .botoes{display:flex;gap:10px;margin-top:20px;width:100%;max-width:400px}
  button{flex:1;padding:15px;border:none;border-radius:15px;font-size:15px;font-weight:700;cursor:pointer}
  .mic{background:#00d4ff;color:#000}
  .mic.ouvindo{background:#ff3b30;color:#fff}
  .acao{background:#1c1c1e;color:#fff;border:1px solid #333}
  input{width:100%;max-width:400px;padding:14px;border-radius:12px;border:1px solid #333;background:#111;color:#fff;margin-top:15px;font-size:16px;text-align:center}
  .backup{margin-top:15px;width:100%;max-width:400px}
  .backup a{display:block;background:#1c1c1e;padding:12px;border-radius:12px;color:#00d4ff;text-decoration:none;text-align:center;margin-top:8px}
  small{color:#888;margin-top:15px;text-align:center}
</style>
</head>
<body>
  <div class="top">
    <div class="logo">J.A.R.V.I.S</div>
    <div class="status" id="status">● Offline</div>
  </div>

  <div class="reator" id="reator"><span>⚡</span></div>
  <div class="fala" id="fala">Olá! Eu sou o JARVIS. Aperte o microfone e fale.</div>

  <input id="nomeInput" placeholder="Seu nome" />
  
  <div class="botoes">
    <button class="mic" id="btnMic">🎙️ Falar</button>
    <button class="acao" onclick="trocarNome()">Trocar Nome</button>
  </div>
  <div class="botoes">
    <button class="acao" onclick="criarCopia('iOS')">📱 Cópia iOS</button>
    <button class="acao" onclick="criarCopia('Android')">🤖 Cópia Android</button>
  </div>

  <div class="backup" id="linksBackup"></div>
  <small>Funciona no iPhone (Safari) e Android (Chrome)<br>Fale: "trocar nome" ou "criar cópia"</small>

<script>
  let nome = localStorage.getItem('jarvis_nome') || 'Chefe';
  document.getElementById('nomeInput').value = nome;
  let falando = false;

  function falar(texto){
    document.getElementById('fala').innerText = texto;
    const u = new SpeechSynthesisUtterance(texto);
    u.lang = 'pt-BR'; u.rate = 1; u.pitch = 1;
    window.speechSynthesis.cancel();
    window.speechSynthesis.speak(u);
  }

  function trocarNome(){
    const novo = document.getElementById('nomeInput').value.trim();
    if(!novo){ falar('Digite o novo nome primeiro.'); return; }
    nome = novo;
    localStorage.setItem('jarvis_nome', nome);
    falar(`Pronto! Agora vou te chamar de ${nome}.`);
  }

  function criarCopia(estilo){
    const dados = {
      sistema: 'JARVIS',
      estilo: estilo,
      versao: '3.0 App',
      usuario: nome,
      backup_em: new Date().toLocaleString('pt-BR'),
      aparencia: estilo === 'iOS' 
        ? { tema: 'Claro / Escuro Automático', fonte: 'SF Pro', icones: 'Arredondados' }
        : { tema: 'Material You', fonte: 'Roboto', icones: 'Adaptativos' },
      config_completa: { nome_usuario: nome, nome_assistente: 'JARVIS' }
    };
    const blob = new Blob([JSON.stringify(dados, null, 2)], {type: 'application/json'});
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `jarvis_backup_${estilo.toLowerCase()}_${Date.now()}.json`;
    a.innerText = `⬇️ Baixar Cópia ${estilo} - ${new Date().toLocaleTimeString()}`;
    document.getElementById('linksBackup').appendChild(a);
    falar(`Cópia no estilo ${estilo} criada! Aperte para baixar.`);
  }

  // MICROFONE - Web Speech API
  const SpeechRec = window.SpeechRecognition || window.webkitSpeechRecognition;
  let rec;
  if(SpeechRec){
    rec = new SpeechRec();
    rec.lang = 'pt-BR';
    rec.continuous = false;
    rec.interimResults = false;
    rec.onstart = () => {
      document.getElementById('status').innerText = '● Ouvindo...';
      document.getElementById('btnMic').classList.add('ouvindo');
      document.getElementById('btnMic').innerText = '🛑 Parar';
    };
    rec.onend = () => {
      document.getElementById('status').innerText = '● Online';
      document.getElementById('btnMic').classList.remove('ouvindo');
      document.getElementById('btnMic').innerText = '🎙️ Falar';
    };
    rec.onresult = (e) => {
      const texto = e.results[0][0].transcript.toLowerCase();
      document.getElementById('fala').innerText = 'Você disse: ' + texto;
      if(texto.includes('trocar nome') || texto.includes('mudar nome')){
        falar('Qual vai ser o novo nome? Digite no campo e aperte Trocar Nome.');
      } else if(texto.includes('criar cópia') || texto.includes('criar copia') || texto.includes('backup')){
        criarCopia('iOS'); setTimeout(()=>criarCopia('Android'), 500);
      } else if(texto.includes('qual meu nome')){
        falar(`Seu nome é ${nome}.`);
      } else if(texto.includes('oi') || texto.includes('olá') || texto.includes('jarvis')){
        falar(`Olá ${nome}, eu sou o Jarvis. Fale trocar nome ou criar cópia.`);
      } else if(texto.includes('sair') || texto.includes('tchau')){
        falar(`Até mais, ${nome}!`);
      } else {
        falar(`Entendi ${texto}, mas por enquanto eu sei trocar nome e criar cópia.`);
      }
    };
    rec.onerror = () => { falar('Não consegui ouvir. Tenta de novo e permite o microfone.'); };
  }

  document.getElementById('btnMic').onclick = () => {
    if(!SpeechRec){ falar('Seu navegador não suporta voz. Use Chrome no Android ou Safari no iPhone.'); return; }
    if(falando){ rec.stop(); falando=false; return; }
    falando=true; rec.start();
  };

  window.onload = () => { falar(`Olá ${nome}, eu sou o Jarvis. Aperte o microfone e fale.`); };
</script>
</body>
</html>
