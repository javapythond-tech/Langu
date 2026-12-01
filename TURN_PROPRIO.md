# Servidor TURN próprio (coturn) — Langú

Resolve o caso de jogadores atrás de CGNAT/roteador restritivo (conectam no 4G, mas não na internet de casa).

## 1. Criar a máquina (Oracle Cloud, plano "Always Free")
1. Crie a conta em cloud.oracle.com (pede cartão só para verificação; não cobra no Always Free).
2. Compute → Instances → Create instance. Imagem **Ubuntu 22.04**. Shape: VM.Standard.E2.1.Micro (Always Free) ou Ampere A1.
3. Marque **Assign a public IPv4 address**. Baixe a chave SSH.
4. Anote o **IP público**.

## 2. Abrir as portas na Oracle (painel)
Networking → Virtual Cloud Networks → sua VCN → Security Lists → Default → Add Ingress Rules (Source 0.0.0.0/0):
- UDP, porta destino **3478**
- TCP, porta destino **3478**
- UDP, portas destino **49152-49252**

## 3. Instalar
Conecte por SSH (`ssh -i chave ubuntu@IP`) e rode, trocando a senha:
```
curl -O https://raw.githubusercontent.com/javapythond-tech/Langu/main/setup_turn.sh
sudo bash setup_turn.sh langu MINHA_SENHA_FORTE
```
(ou cole o conteúdo do setup_turn.sh num arquivo e rode igual). Deve terminar com `active` e `PRONTO`.

## 4. Testar
Abra https://webrtc.github.io/samples/src/content/peerconnection/trickle-ice/ , escolha "Add Server":
`turn:SEU_IP:3478` + usuário + senha, clique "Gather candidates". Se aparecer candidato do tipo **relay**, funciona.

## 5. Ligar no jogo
Me mande IP, usuário e senha, ou edite em `src/6_net.js`: `const TURN={host:'IP',user:'langu',pass:'SENHA'};`

Notas: o servidor só repassa tráfego quando a conexão direta falha. Usuário/senha ficam visíveis no código do jogo (inevitável sem servidor de credenciais), por isso o script limita a 100 conexões e bloqueia redes privadas. Se quiser limite de banda, troque `bps-capacity` no /etc/turnserver.conf.
