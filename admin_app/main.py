"""
ND — Admin App
Janela principal, no estilo do Passly (CustomTkinter).
Corre com: python main.py
"""

import threading
from datetime import date

import customtkinter as ctk
from tkinter import messagebox

import api_client
from api_client import APIError

ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("blue")

DIAS_SEMANA = ["Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado", "Domingo"]


def executar_em_background(widget, tarefa, ao_sucesso=None, ao_erro=None):
    """
    Corre `tarefa` (uma função sem argumentos, normalmente uma chamada ao
    api_client) numa thread separada, para não bloquear a janela.
    `ao_sucesso`/`ao_erro` são chamados de volta na thread principal (via
    `widget.after`), porque o Tkinter não é thread-safe para mexer em
    widgets a partir de outra thread.
    """
    def correr():
        try:
            resultado = tarefa()
        except APIError as erro:
            if ao_erro:
                widget.after(0, lambda: ao_erro(erro))
            else:
                widget.after(0, lambda: messagebox.showerror("Erro", str(erro)))
            return
        if ao_sucesso:
            widget.after(0, lambda: ao_sucesso(resultado))

    threading.Thread(target=correr, daemon=True).start()


class App(ctk.CTk):
    def __init__(self):
        super().__init__()
        self.title("ND — Nature Derme Calendar")
        self.geometry("1000x650")
        self.minsize(800, 550)

        self.tabview = ctk.CTkTabview(self)
        self.tabview.pack(fill="both", expand=True, padx=16, pady=16)

        self.tab_staff = self.tabview.add("Staff")
        self.tab_servicos = self.tabview.add("Serviços")
        self.tab_horarios = self.tabview.add("Horários")
        self.tab_marcacoes = self.tabview.add("Marcações")

        self.aba_staff = AbaStaff(self.tab_staff)
        self.aba_staff.pack(fill="both", expand=True)

        self.aba_servicos = AbaServicos(self.tab_servicos)
        self.aba_servicos.pack(fill="both", expand=True)

        self.aba_horarios = AbaHorarios(self.tab_horarios)
        self.aba_horarios.pack(fill="both", expand=True)

        self.aba_marcacoes = AbaMarcacoes(self.tab_marcacoes)
        self.aba_marcacoes.pack(fill="both", expand=True)


class AbaStaff(ctk.CTkFrame):
    """Lista de staff + formulário para adicionar novo."""

    def __init__(self, master):
        super().__init__(master, fg_color="transparent")
        self._cache: list[dict] = []

        form = ctk.CTkFrame(self)
        form.pack(fill="x", padx=8, pady=8)

        self.input_nome = ctk.CTkEntry(form, placeholder_text="Nome")
        self.input_nome.grid(row=0, column=0, padx=4, pady=4, sticky="ew")

        self.input_email = ctk.CTkEntry(form, placeholder_text="Email")
        self.input_email.grid(row=0, column=1, padx=4, pady=4, sticky="ew")

        self.input_telefone = ctk.CTkEntry(form, placeholder_text="Telefone")
        self.input_telefone.grid(row=0, column=2, padx=4, pady=4, sticky="ew")

        btn_adicionar = ctk.CTkButton(form, text="+ Adicionar", command=self.adicionar_staff)
        btn_adicionar.grid(row=0, column=3, padx=4, pady=4)

        form.grid_columnconfigure((0, 1, 2), weight=1)

        self.lista = ctk.CTkScrollableFrame(self, label_text="Staff")
        self.lista.pack(fill="both", expand=True, padx=8, pady=8)

        self.atualizar_lista()

    def atualizar_lista(self):
        for widget in self.lista.winfo_children():
            widget.destroy()
        ctk.CTkLabel(self.lista, text="A carregar...").pack(pady=8)
        threading.Thread(target=self._carregar_em_background, daemon=True).start()

    def _carregar_em_background(self):
        try:
            staff = api_client.listar_staff()
        except APIError as erro:
            self.after(0, lambda: self._mostrar_erro(erro))
            return
        self._cache = staff
        self.after(0, lambda: self._renderizar(self._cache))

    def _mostrar_erro(self, erro):
        for widget in self.lista.winfo_children():
            widget.destroy()
        messagebox.showerror("Erro", str(erro))

    def _renderizar(self, staff):
        for widget in self.lista.winfo_children():
            widget.destroy()

        if not staff:
            ctk.CTkLabel(self.lista, text="Ainda não há staff registado.").pack(pady=8)
            return

        for pessoa in staff:
            linha = ctk.CTkFrame(self.lista)
            linha.pack(fill="x", pady=2)

            texto = f"{pessoa['nome']}"
            if pessoa.get("email"):
                texto += f"  ·  {pessoa['email']}"
            if pessoa.get("telefone"):
                texto += f"  ·  {pessoa['telefone']}"
            if not pessoa.get("ativo", True):
                texto += "  (inativo)"

            ctk.CTkLabel(linha, text=texto, anchor="w").pack(side="left", padx=8, fill="x", expand=True)

            btn_apagar = ctk.CTkButton(
                linha, text="Remover", width=80, fg_color="#a83232", hover_color="#7a2424",
                command=lambda pid=pessoa["id"]: self.apagar_staff(pid),
            )
            btn_apagar.pack(side="right", padx=8, pady=4)

    def adicionar_staff(self):
        nome = self.input_nome.get().strip()
        if not nome:
            messagebox.showwarning("Falta o nome", "Preenche o nome do staff.")
            return

        email = self.input_email.get().strip()
        telefone = self.input_telefone.get().strip()

        def ao_sucesso(novo_staff):
            self.input_nome.delete(0, "end")
            self.input_email.delete(0, "end")
            self.input_telefone.delete(0, "end")
            self._cache.append(novo_staff)
            self._renderizar(self._cache)

        executar_em_background(
            self, lambda: api_client.criar_staff(nome=nome, email=email, telefone=telefone), ao_sucesso
        )

    def apagar_staff(self, staff_id: int):
        if not messagebox.askyesno("Confirmar", "Remover este staff? Esta ação não pode ser desfeita."):
            return

        def ao_sucesso(_resultado):
            self._cache = [p for p in self._cache if p["id"] != staff_id]
            self._renderizar(self._cache)

        executar_em_background(self, lambda: api_client.apagar_staff(staff_id), ao_sucesso)


class AbaServicos(ctk.CTkFrame):
    """Lista de serviços + formulário para adicionar novo."""

    def __init__(self, master):
        super().__init__(master, fg_color="transparent")
        self._cache: list[dict] = []

        form = ctk.CTkFrame(self)
        form.pack(fill="x", padx=8, pady=8)

        self.input_nome = ctk.CTkEntry(form, placeholder_text="Nome do serviço")
        self.input_nome.grid(row=0, column=0, padx=4, pady=4, sticky="ew")

        self.input_duracao = ctk.CTkEntry(form, placeholder_text="Duração (min)")
        self.input_duracao.grid(row=0, column=1, padx=4, pady=4, sticky="ew")

        self.input_preco = ctk.CTkEntry(form, placeholder_text="Preço (€)")
        self.input_preco.grid(row=0, column=2, padx=4, pady=4, sticky="ew")

        btn_adicionar = ctk.CTkButton(form, text="+ Adicionar", command=self.adicionar_servico)
        btn_adicionar.grid(row=0, column=3, padx=4, pady=4)

        form.grid_columnconfigure((0, 1, 2), weight=1)

        self.lista = ctk.CTkScrollableFrame(self, label_text="Serviços")
        self.lista.pack(fill="both", expand=True, padx=8, pady=8)

        self.atualizar_lista()

    def atualizar_lista(self):
        for widget in self.lista.winfo_children():
            widget.destroy()
        ctk.CTkLabel(self.lista, text="A carregar...").pack(pady=8)
        threading.Thread(target=self._carregar_em_background, daemon=True).start()

    def _carregar_em_background(self):
        try:
            servicos = api_client.listar_servicos()
        except APIError as erro:
            self.after(0, lambda: self._mostrar_erro(erro))
            return
        self._cache = servicos
        self.after(0, lambda: self._renderizar(self._cache))

    def _mostrar_erro(self, erro):
        for widget in self.lista.winfo_children():
            widget.destroy()
        messagebox.showerror("Erro", str(erro))

    def _renderizar(self, servicos):
        for widget in self.lista.winfo_children():
            widget.destroy()

        if not servicos:
            ctk.CTkLabel(self.lista, text="Ainda não há serviços registados.").pack(pady=8)
            return

        for servico in servicos:
            linha = ctk.CTkFrame(self.lista)
            linha.pack(fill="x", pady=2)

            texto = f"{servico['nome']}  ·  {servico['duracao_minutos']} min"
            if servico.get("preco") is not None:
                texto += f"  ·  {servico['preco']:.2f} €"

            ctk.CTkLabel(linha, text=texto, anchor="w").pack(side="left", padx=8, fill="x", expand=True)

            btn_apagar = ctk.CTkButton(
                linha, text="Remover", width=80, fg_color="#a83232", hover_color="#7a2424",
                command=lambda sid=servico["id"]: self.apagar_servico(sid),
            )
            btn_apagar.pack(side="right", padx=8, pady=4)

    def adicionar_servico(self):
        nome = self.input_nome.get().strip()
        duracao_texto = self.input_duracao.get().strip()

        if not nome or not duracao_texto:
            messagebox.showwarning("Campos em falta", "Preenche o nome e a duração.")
            return

        try:
            duracao = int(duracao_texto)
        except ValueError:
            messagebox.showwarning("Duração inválida", "A duração tem de ser um número de minutos.")
            return

        preco_texto = self.input_preco.get().strip()
        preco = None
        if preco_texto:
            try:
                preco = float(preco_texto.replace(",", "."))
            except ValueError:
                messagebox.showwarning("Preço inválido", "O preço tem de ser um número.")
                return

        def ao_sucesso(novo_servico):
            self.input_nome.delete(0, "end")
            self.input_duracao.delete(0, "end")
            self.input_preco.delete(0, "end")
            self._cache.append(novo_servico)
            self._renderizar(self._cache)

        executar_em_background(
            self,
            lambda: api_client.criar_servico(nome=nome, duracao_minutos=duracao, preco=preco),
            ao_sucesso,
        )

    def apagar_servico(self, servico_id: int):
        if not messagebox.askyesno("Confirmar", "Remover este serviço?"):
            return

        def ao_sucesso(_resultado):
            self._cache = [s for s in self._cache if s["id"] != servico_id]
            self._renderizar(self._cache)

        executar_em_background(self, lambda: api_client.apagar_servico(servico_id), ao_sucesso)


class AbaHorarios(ctk.CTkFrame):
    """Escolhe um staff e gere a disponibilidade semanal dele."""

    def __init__(self, master):
        super().__init__(master, fg_color="transparent")
        self.staff_map: dict[str, int] = {}  # nome exibido -> id
        self._cache: list[dict] = []

        seletor = ctk.CTkFrame(self)
        seletor.pack(fill="x", padx=8, pady=8)

        ctk.CTkLabel(seletor, text="Staff:").pack(side="left", padx=(8, 4))
        self.dropdown_staff = ctk.CTkOptionMenu(seletor, values=["—"], command=self.on_staff_selecionado)
        self.dropdown_staff.pack(side="left", padx=4)

        btn_recarregar = ctk.CTkButton(seletor, text="Recarregar staff", width=130, command=self.carregar_staff)
        btn_recarregar.pack(side="left", padx=8)

        form = ctk.CTkFrame(self)
        form.pack(fill="x", padx=8, pady=8)

        ctk.CTkLabel(form, text="Dia:").grid(row=0, column=0, padx=4, pady=4)
        self.dropdown_dia = ctk.CTkOptionMenu(form, values=DIAS_SEMANA)
        self.dropdown_dia.grid(row=0, column=1, padx=4, pady=4)

        self.input_hora_inicio = ctk.CTkEntry(form, placeholder_text="Início (HH:MM)")
        self.input_hora_inicio.grid(row=0, column=2, padx=4, pady=4)

        self.input_hora_fim = ctk.CTkEntry(form, placeholder_text="Fim (HH:MM)")
        self.input_hora_fim.grid(row=0, column=3, padx=4, pady=4)

        btn_adicionar = ctk.CTkButton(form, text="+ Adicionar horário", command=self.adicionar_horario)
        btn_adicionar.grid(row=0, column=4, padx=4, pady=4)

        self.lista = ctk.CTkScrollableFrame(self, label_text="Horários")
        self.lista.pack(fill="both", expand=True, padx=8, pady=8)

        self.carregar_staff()

    def carregar_staff(self):
        self.dropdown_staff.configure(values=["A carregar..."])
        self.dropdown_staff.set("A carregar...")
        threading.Thread(target=self._carregar_staff_background, daemon=True).start()

    def _carregar_staff_background(self):
        try:
            staff = api_client.listar_staff()
        except APIError as erro:
            self.after(0, lambda: messagebox.showerror("Erro", str(erro)))
            return
        self.after(0, lambda: self._preencher_dropdown_staff(staff))

    def _preencher_dropdown_staff(self, staff):
        if not staff:
            self.dropdown_staff.configure(values=["— sem staff —"])
            self.dropdown_staff.set("— sem staff —")
            self.staff_map = {}
            return

        self.staff_map = {pessoa["nome"]: pessoa["id"] for pessoa in staff}
        nomes = list(self.staff_map.keys())
        self.dropdown_staff.configure(values=nomes)
        self.dropdown_staff.set(nomes[0])
        self.on_staff_selecionado(nomes[0])

    def on_staff_selecionado(self, nome_selecionado: str):
        self.atualizar_lista()

    def staff_id_atual(self) -> int | None:
        nome = self.dropdown_staff.get()
        return self.staff_map.get(nome)

    def atualizar_lista(self):
        for widget in self.lista.winfo_children():
            widget.destroy()

        staff_id = self.staff_id_atual()
        if staff_id is None:
            ctk.CTkLabel(self.lista, text="Adiciona staff primeiro, na aba Staff.").pack(pady=8)
            return

        ctk.CTkLabel(self.lista, text="A carregar...").pack(pady=8)
        threading.Thread(target=self._carregar_horarios_background, args=(staff_id,), daemon=True).start()

    def _carregar_horarios_background(self, staff_id: int):
        try:
            horarios = api_client.listar_horarios(staff_id)
        except APIError as erro:
            self.after(0, lambda: self._mostrar_erro(erro))
            return
        self._cache = horarios
        self.after(0, lambda: self._renderizar(self._cache))

    def _mostrar_erro(self, erro):
        for widget in self.lista.winfo_children():
            widget.destroy()
        messagebox.showerror("Erro", str(erro))

    def _renderizar(self, horarios):
        for widget in self.lista.winfo_children():
            widget.destroy()

        if not horarios:
            ctk.CTkLabel(self.lista, text="Sem horários definidos para este staff.").pack(pady=8)
            return

        for horario in horarios:
            linha = ctk.CTkFrame(self.lista)
            linha.pack(fill="x", pady=2)

            dia_nome = DIAS_SEMANA[horario["dia_semana"]]
            texto = f"{dia_nome}: {horario['hora_inicio']} — {horario['hora_fim']}"

            ctk.CTkLabel(linha, text=texto, anchor="w").pack(side="left", padx=8, fill="x", expand=True)

            btn_apagar = ctk.CTkButton(
                linha, text="Remover", width=80, fg_color="#a83232", hover_color="#7a2424",
                command=lambda hid=horario["id"]: self.apagar_horario(hid),
            )
            btn_apagar.pack(side="right", padx=8, pady=4)

    def adicionar_horario(self):
        staff_id = self.staff_id_atual()
        if staff_id is None:
            messagebox.showwarning("Sem staff", "Escolhe um staff primeiro.")
            return

        dia_semana = DIAS_SEMANA.index(self.dropdown_dia.get())
        hora_inicio = self.input_hora_inicio.get().strip()
        hora_fim = self.input_hora_fim.get().strip()

        if not hora_inicio or not hora_fim:
            messagebox.showwarning("Campos em falta", "Preenche a hora de início e de fim (formato HH:MM).")
            return

        def ao_sucesso(novo_horario):
            self.input_hora_inicio.delete(0, "end")
            self.input_hora_fim.delete(0, "end")
            self._cache.append(novo_horario)
            self._renderizar(self._cache)

        executar_em_background(
            self,
            lambda: api_client.criar_horario(staff_id, dia_semana, hora_inicio, hora_fim),
            ao_sucesso,
        )

    def apagar_horario(self, horario_id: int):
        if not messagebox.askyesno("Confirmar", "Remover este horário?"):
            return
        def ao_sucesso(_resultado):
            self._cache = [h for h in self._cache if h["id"] != horario_id]
            self._renderizar(self._cache)

        executar_em_background(self, lambda: api_client.apagar_horario(horario_id), ao_sucesso)


class AbaMarcacoes(ctk.CTkFrame):
    """Lista marcações, permite cancelar. Por defeito só mostra as futuras."""

    def __init__(self, master):
        super().__init__(master, fg_color="transparent")
        self.mostrar_todas = False
        self._marcacoes_cache = []

        topo = ctk.CTkFrame(self, fg_color="transparent")
        topo.pack(fill="x", padx=8, pady=8)

        self.switch_todas = ctk.CTkSwitch(
            topo, text="Mostrar histórico completo", command=self.on_toggle_todas
        )
        self.switch_todas.pack(side="left")

        btn_recarregar = ctk.CTkButton(topo, text="Recarregar", command=self.atualizar_lista)
        btn_recarregar.pack(side="right")

        self.lista = ctk.CTkScrollableFrame(self, label_text="Marcações")
        self.lista.pack(fill="both", expand=True, padx=8, pady=8)

        self.atualizar_lista()

    def on_toggle_todas(self):
        self.mostrar_todas = self.switch_todas.get() == 1
        self._renderizar(self._marcacoes_cache)

    def atualizar_lista(self):
        for widget in self.lista.winfo_children():
            widget.destroy()
        ctk.CTkLabel(self.lista, text="A carregar...").pack(pady=8)
        threading.Thread(target=self._carregar_em_background, daemon=True).start()

    def _carregar_em_background(self):
        try:
            marcacoes = api_client.listar_marcacoes()
        except APIError as erro:
            self.after(0, lambda: self._mostrar_erro(erro))
            return
        self._marcacoes_cache = marcacoes
        self.after(0, lambda: self._renderizar(marcacoes))

    def _mostrar_erro(self, erro):
        for widget in self.lista.winfo_children():
            widget.destroy()
        messagebox.showerror("Erro", str(erro))

    def _renderizar(self, marcacoes):
        for widget in self.lista.winfo_children():
            widget.destroy()

        if not self.mostrar_todas:
            hoje = date.today().isoformat()
            marcacoes = [m for m in marcacoes if m["data"] >= hoje]

        if not marcacoes:
            texto = "Sem marcações futuras." if not self.mostrar_todas else "Ainda não há marcações."
            ctk.CTkLabel(self.lista, text=texto).pack(pady=8)
            return

        for marcacao in marcacoes:
            linha = ctk.CTkFrame(self.lista)
            linha.pack(fill="x", pady=2)

            estado = marcacao["estado"]
            texto = (
                f"{marcacao['data']} {marcacao['hora_inicio']}  ·  "
                f"{marcacao['cliente_nome']}  ·  [{estado}]"
            )

            cor = "gray60" if estado == "cancelada" else None
            ctk.CTkLabel(linha, text=texto, anchor="w", text_color=cor).pack(
                side="left", padx=8, fill="x", expand=True
            )

            if estado != "cancelada":
                btn_cancelar = ctk.CTkButton(
                    linha, text="Cancelar", width=90, fg_color="#a83232", hover_color="#7a2424",
                    command=lambda mid=marcacao["id"]: self.cancelar(mid),
                )
                btn_cancelar.pack(side="right", padx=8, pady=4)

    def cancelar(self, marcacao_id: int):
        if not messagebox.askyesno("Confirmar", "Cancelar esta marcação?"):
            return

        def ao_sucesso(_resultado):
            for marcacao in self._marcacoes_cache:
                if marcacao["id"] == marcacao_id:
                    marcacao["estado"] = "cancelada"
            self._renderizar(self._marcacoes_cache)

        executar_em_background(self, lambda: api_client.cancelar_marcacao(marcacao_id), ao_sucesso)


if __name__ == "__main__":
    app = App()
    app.mainloop()
