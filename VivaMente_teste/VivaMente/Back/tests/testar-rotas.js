/**
 * Teste de rotas (online) da API VivaMente.
 * Requer Node 18+ (usa fetch nativo). Nenhuma dependência extra.
 *
 * Uso (Windows PowerShell):
 *   $env:PSI_EMAIL="psicologo@teste.com"; $env:PSI_SENHA="123456"
 *   $env:PAC_EMAIL="paciente@teste.com";  $env:PAC_SENHA="123456"
 *   node tests/testar-rotas.js
 *
 * Variáveis:
 *   API_URL     (padrão: https://back-vivamente-vercel-ee3j.vercel.app)
 *   PSI_EMAIL / PSI_SENHA   psicólogo existente que tenha ao menos 1 paciente
 *   PAC_EMAIL / PAC_SENHA   paciente desse psicólogo
 *   TESTAR_CHAT=1           inclui a rota de mensagem (usa o OpenRouter)
 *
 * O script cria uma tarefa e uma recompensa de teste e apaga ao final.
 */
const API = (process.env.API_URL || "https://back-vivamente-vercel-ee3j.vercel.app").replace(/\/+$/, "");
const { PSI_EMAIL, PSI_SENHA, PAC_EMAIL, PAC_SENHA } = process.env;

let ok = 0, falhas = 0;
const resumo = [];

async function req(metodo, caminho, { token, corpo } = {}) {
    const headers = { "Content-Type": "application/json" };
    if (token) headers.Authorization = "Bearer " + token;
    const r = await fetch(API + caminho, {
        method: metodo,
        headers,
        body: corpo !== undefined ? JSON.stringify(corpo) : undefined
    });
    let dados = null;
    try { dados = await r.json(); } catch { /* sem corpo */ }
    return { status: r.status, dados };
}

function checar(nome, condicao, detalhe = "") {
    if (condicao) { ok++; resumo.push(`  OK    ${nome}`); }
    else { falhas++; resumo.push(`  FALHA ${nome} ${detalhe}`); }
}

(async () => {
    console.log("API:", API);

    // ---------- Saúde ----------
    let r = await req("GET", "/health");
    checar("GET /health -> 200", r.status === 200, `(recebido ${r.status})`);

    // ---------- Autenticação ----------
    r = await req("POST", "/auth/login", { corpo: {} });
    checar("POST /auth/login sem campos -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("POST", "/auth/login", {
        corpo: { email: "nao.existe@teste.com", senha: "errada", tipo: "paciente" }
    });
    checar("POST /auth/login credenciais inválidas -> 401", r.status === 401, `(recebido ${r.status})`);

    r = await req("GET", "/tarefas/listar");
    checar("GET /tarefas/listar sem token -> 401", r.status === 401, `(recebido ${r.status})`);

    if (!PSI_EMAIL || !PSI_SENHA || !PAC_EMAIL || !PAC_SENHA) {
        console.log("\nDefina PSI_EMAIL, PSI_SENHA, PAC_EMAIL e PAC_SENHA para testar as rotas autenticadas.");
        return finalizar();
    }

    const loginPsi = await req("POST", "/auth/login", {
        corpo: { email: PSI_EMAIL, senha: PSI_SENHA, tipo: "psicologo" }
    });
    checar("Login psicólogo -> 200 + token", loginPsi.status === 200 && !!loginPsi.dados?.token, `(recebido ${loginPsi.status})`);
    const loginPac = await req("POST", "/auth/login", {
        corpo: { email: PAC_EMAIL, senha: PAC_SENHA, tipo: "paciente" }
    });
    checar("Login paciente -> 200 + token", loginPac.status === 200 && !!loginPac.dados?.token, `(recebido ${loginPac.status})`);
    if (!loginPsi.dados?.token || !loginPac.dados?.token) return finalizar();

    const tPsi = loginPsi.dados.token;
    const tPac = loginPac.dados.token;
    const idPac = loginPac.dados.usuario.id;

    // ---------- Pacientes do psicólogo ----------
    r = await req("GET", "/psicologo/meus-pacientes", { token: tPsi });
    checar("GET /psicologo/meus-pacientes (psicólogo) -> 200 lista", r.status === 200 && Array.isArray(r.dados), `(recebido ${r.status})`);
    r = await req("GET", "/psicologo/meus-pacientes", { token: tPac });
    checar("GET /psicologo/meus-pacientes (paciente) -> 403", r.status === 403, `(recebido ${r.status})`);

    // ---------- Tarefas ----------
    r = await req("POST", "/tarefas/cadastrar", { token: tPac, corpo: { nome: "x", pacienteId: idPac } });
    checar("POST /tarefas/cadastrar (paciente) -> 403", r.status === 403, `(recebido ${r.status})`);

    r = await req("POST", "/tarefas/cadastrar", { token: tPsi, corpo: { descricao: "sem nome", pacienteId: idPac } });
    checar("POST /tarefas/cadastrar sem nome -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("POST", "/tarefas/cadastrar", {
        token: tPsi,
        corpo: { nome: "[TESTE] Beber água", descricao: "Teste automático", pontos: 5, pacienteId: idPac }
    });
    checar("POST /tarefas/cadastrar (psicólogo) -> 201", r.status === 201, `(recebido ${r.status})`);
    const tarefaId = r.dados?.id;

    r = await req("GET", "/tarefas/listar", { token: tPac });
    checar("GET /tarefas/listar (paciente) contém a tarefa", r.status === 200 && r.dados.some(t => t.id === tarefaId));

    r = await req("PUT", "/tarefas/atualizar/" + tarefaId, { token: tPac, corpo: { nome: "hack" } });
    checar("PUT /tarefas/atualizar (paciente muda nome) -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("PUT", "/tarefas/atualizar/" + tarefaId, { token: tPac, corpo: { status: "concluida" } });
    checar("PUT /tarefas/atualizar (paciente conclui) -> 200", r.status === 200 && r.dados?.status === "concluida", `(recebido ${r.status})`);

    r = await req("DELETE", "/tarefas/excluir/" + tarefaId, { token: tPac });
    checar("DELETE /tarefas/excluir (paciente) -> 403", r.status === 403, `(recebido ${r.status})`);

    r = await req("DELETE", "/tarefas/excluir/" + tarefaId, { token: tPsi });
    checar("DELETE /tarefas/excluir (psicólogo) -> 200", r.status === 200, `(recebido ${r.status})`);

    r = await req("GET", "/tarefas/buscar/abc", { token: tPsi });
    checar("GET /tarefas/buscar/abc (id inválido) -> 400", r.status === 400, `(recebido ${r.status})`);

    // ---------- Recompensas ----------
    r = await req("POST", "/recompensas/cadastrar", { token: tPac, corpo: { nome: "x", preco: 1 } });
    checar("POST /recompensas/cadastrar (paciente) -> 403", r.status === 403, `(recebido ${r.status})`);

    r = await req("POST", "/recompensas/cadastrar", { token: tPsi, corpo: { nome: "[TESTE] Item", preco: 0 } });
    checar("POST /recompensas/cadastrar preço 0 -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("POST", "/recompensas/cadastrar", {
        token: tPsi,
        corpo: { nome: "[TESTE] Item caro", descricao: "Teste automático", preco: 999999 }
    });
    checar("POST /recompensas/cadastrar (psicólogo) -> 201", r.status === 201, `(recebido ${r.status})`);
    const recId = r.dados?.id;

    r = await req("GET", "/recompensas/listar", { token: tPac });
    checar("GET /recompensas/listar (paciente) -> 200 lista", r.status === 200 && Array.isArray(r.dados), `(recebido ${r.status})`);

    r = await req("POST", "/recompensas/comprar/" + recId, { token: tPac });
    checar("POST /recompensas/comprar sem pontos -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("POST", "/recompensas/comprar/" + recId, { token: tPsi });
    checar("POST /recompensas/comprar (psicólogo) -> 403", r.status === 403, `(recebido ${r.status})`);

    r = await req("DELETE", "/recompensas/excluir/" + recId, { token: tPsi });
    checar("DELETE /recompensas/excluir (psicólogo) -> 200", r.status === 200, `(recebido ${r.status})`);

    // ---------- Chat (Toquinho) ----------
    r = await req("POST", "/chat/criar", { token: tPsi });
    checar("POST /chat/criar (psicólogo) -> 400", r.status === 400, `(recebido ${r.status})`);

    r = await req("POST", "/chat/criar", { token: tPac });
    checar("POST /chat/criar (paciente) -> 201", r.status === 201, `(recebido ${r.status})`);
    const conversaId = r.dados?.id;

    r = await req("GET", "/chat/listar", { token: tPac });
    checar("GET /chat/listar (paciente) contém a conversa", r.status === 200 && r.dados.some(c => c.id === conversaId));

    r = await req("POST", `/chat/${conversaId}/mensagem`, { token: tPac, corpo: { texto: "   " } });
    checar("POST /chat/:id/mensagem vazia -> 400", r.status === 400, `(recebido ${r.status})`);

    if (process.env.TESTAR_CHAT === "1") {
        r = await req("POST", `/chat/${conversaId}/mensagem`, { token: tPac, corpo: { texto: "Oi, tudo bem?" } });
        checar("POST /chat/:id/mensagem -> 200 com resposta", r.status === 200 && !!r.dados?.resposta, `(recebido ${r.status}: ${r.dados?.mensagem || ""})`);
    }

    r = await req("DELETE", "/chat/" + conversaId, { token: tPac });
    checar("DELETE /chat/:id (paciente) -> 200", r.status === 200, `(recebido ${r.status})`);

    finalizar();
})().catch(e => {
    console.error("Erro inesperado:", e.message);
    process.exit(2);
});

function finalizar() {
    console.log("\n" + resumo.join("\n"));
    console.log(`\n${ok} passaram, ${falhas} falharam.`);
    process.exit(falhas ? 1 : 0);
}
