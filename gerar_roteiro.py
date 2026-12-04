"""Gera o roteiro de coleta de imagens para o dataset BPSEE em formato .docx."""
from __future__ import annotations
from docx import Document
from docx.shared import Pt, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement


def set_cell_bg(cell, hex_color: str) -> None:
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tcPr.append(shd)


def add_paragraph(doc: Document, text: str, size: int = 10, bold: bool = False) -> None:
    p = doc.add_paragraph()
    r = p.add_run(text)
    r.font.size = Pt(size)
    r.bold = bold


def add_table(doc: Document, headers: list[str], rows: list[list[str]],
              header_color: str = "2E7D32") -> None:
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.style = "Table Grid"
    table.alignment = WD_TABLE_ALIGNMENT.LEFT
    for i, h in enumerate(headers):
        cell = table.rows[0].cells[i]
        set_cell_bg(cell, header_color)
        run = cell.paragraphs[0].add_run(h)
        run.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(10)
    for ri, row in enumerate(rows):
        bg = "F1F8E9" if ri % 2 == 0 else "FFFFFF"
        for ci, val in enumerate(row):
            cell = table.rows[ri + 1].cells[ci]
            set_cell_bg(cell, bg)
            cell.paragraphs[0].add_run(val).font.size = Pt(9)


def add_checklist(doc: Document, items: list[str]) -> None:
    for item in items:
        p = doc.add_paragraph(style="List Bullet")
        p.add_run(f"☐  {item}").font.size = Pt(10)


def add_aviso(doc: Document, texto: str) -> None:
    p = doc.add_paragraph()
    r = p.add_run(f"⚠️  {texto}")
    r.bold = True
    r.font.size = Pt(10)
    r.font.color.rgb = RGBColor(0xE6, 0x51, 0x00)


def build() -> None:
    doc = Document()
    for section in doc.sections:
        section.top_margin = Cm(2)
        section.bottom_margin = Cm(2)
        section.left_margin = Cm(2.5)
        section.right_margin = Cm(2.5)

    # Capa
    h = doc.add_heading("BPSEE", 0)
    h.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p = doc.add_paragraph()
    r = p.add_run("Roteiro de Coleta de Imagens para Dataset")
    r.font.size = Pt(16)
    r.bold = True
    p2 = doc.add_paragraph()
    r2 = p2.add_run("Sistema de Visão Computacional — Análise de Pés de Laranja\n"
                     "Versão 1.0  |  Método SDD (Speak Driven Design)")
    r2.font.size = Pt(11)
    r2.font.color.rgb = RGBColor(0x55, 0x55, 0x55)
    doc.add_paragraph()

    # 1. Objetivo
    doc.add_heading("1. Objetivo", 1)
    add_paragraph(doc,
        "Este roteiro orienta a coleta de imagens de campo para treinar os dois modelos "
        "de visão computacional do BPSEE:\n\n"
        "• modelo_arvore — detecta frutos, estágio de maturação e saúde da copa (Modo Árvore).\n"
        "• modelo_doenca — classifica folha/fruta como saudável ou com Greening/HLB "
        "(Modos Folha e Fruta).\n\n"
        "As imagens são depositadas em 'training/datasets/raw/' do projeto BPSEE.")

    # 2. Variedades
    doc.add_heading("2. Variedades-alvo", 1)
    add_paragraph(doc,
        "O sistema trabalha com 7 variedades. A variedade não é detectada automaticamente "
        "— é informada pelo usuário no app. O dataset deve cobrir todas as variedades "
        "para que o modelo generalize bem visualmente.")
    add_table(doc,
        ["#", "Variedade", "Características visuais relevantes"],
        [
            ["1", "Pêra", "Fruto médio-pequeno, polpa suculenta, coloração alaranjada intensa"],
            ["2", "Valência Americana", "Fruto grande, casca lisa, coloração amarelo-laranja"],
            ["3", "Valência", "Semelhante à Americana, copa densa, tardio"],
            ["4", "Pêra Rio", "Clone da Pêra, fruto médio, muito cultivado em SP"],
            ["5", "Natal", "Fruto médio, tardio, copa aberta, coloração laranja-clara"],
            ["6", "Hamlin", "Fruto pequeno-médio, precoce, copa compacta"],
            ["7", "Folha Murcha", "Clone da Pêra, folhas com aspecto encurvado característico"],
        ])

    # 3. Modos de captura
    doc.add_heading("3. Modos de Captura", 1)
    add_paragraph(doc,
        "O app BPSEE possui 3 modos de captura. Cada modo gera um tipo diferente "
        "de análise e requer um protocolo de fotografia específico.")

    # 3.1 Árvore
    doc.add_heading("3.1  Modo Árvore — Copa completa", 2)
    add_paragraph(doc,
        "Finalidade: detectar frutos (3 classes de maturação), estimar quantidade "
        "e avaliar saúde geral da árvore.")
    add_table(doc,
        ["Item", "Especificação"],
        [
            ["Distância", "2 a 5 metros da copa"],
            ["Enquadramento", "Copa inteira ou maior parte visível no quadro"],
            ["Foco", "Nítida, sem tremor — use as duas mãos ou apoio"],
            ["Resolução mínima", "1280 px no maior lado (câmera do celular basta)"],
            ["Ângulos obrigatórios", "Mínimo 2 por árvore: frontal e lateral (45°)"],
            ["Altura do fotógrafo", "Nível dos olhos e, se possível, também mais baixo"],
            ["Horários", "Manhã (7h–9h), meio-dia (11h–13h) e tarde (15h–17h)"],
            ["Condições de luz", "Dia ensolarado E dia nublado (ambos obrigatórios)"],
            ["Fundo", "Evitar copas de outras árvores sobrepostas sempre que possível"],
            ["Estágios de maturação", "Fotografar árvores com frutos verdes, maduros E sobrematuros"],
            ["Saúde da árvore", "Fotografar árvores claramente saudáveis E com sinais de doença"],
            ["Quantidade mínima", "30 fotos por variedade = 210 fotos no total"],
        ])
    doc.add_paragraph()
    add_aviso(doc, "Nunca fotografie sempre a mesma árvore. Varie as plantas por variedade.")

    # 3.2 Folha
    doc.add_heading("3.2  Modo Folha — Folha próxima", 2)
    add_paragraph(doc, "Finalidade: detectar sintoma de Greening (HLB) em folha individual.")
    add_table(doc,
        ["Item", "Especificação"],
        [
            ["Distância", "10 a 30 cm da folha"],
            ["Enquadramento", "1 a 3 folhas preenchendo a maior parte do quadro"],
            ["Foco", "Folha completamente nítida — sintoma deve ser legível na foto"],
            ["Resolução mínima", "1280 px no maior lado"],
            ["Fundo", "Fundo neutro (cartão branco/cinza) é ideal; fundo natural é aceito"],
            ["Iluminação", "Luz natural difusa preferida; evitar sombra direta sobre a folha"],
            ["Folhas saudáveis", "Cor verde uniforme, sem manchas, sem deformações"],
            ["Folhas com Greening", "Mancha CLORÓTICA ASSIMÉTRICA (diferente dos dois lados da nervura central)"],
            ["Partes da copa", "Coletar folhas de diferentes alturas e posições da copa"],
            ["Quantidade mínima", "~105 saudáveis + ~105 greening = 210 fotos"],
        ])
    doc.add_paragraph()
    add_aviso(doc,
        "CRÍTICO: só rotule como 'greening' folhas com diagnóstico CONFIRMADO por agrônomo "
        "ou análise laboratorial. Rótulos errados destroem o modelo.")
    add_paragraph(doc,
        "Sintoma-chave na folha: amarelamento (clorose) ASSIMÉTRICO — afeta um lado "
        "diferente do outro em relação à nervura central. Deficiência nutricional é "
        "SIMÉTRICA. Greening é sempre assimétrico.")

    # 3.3 Fruta
    doc.add_heading("3.3  Modo Fruta — Fruta próxima", 2)
    add_paragraph(doc, "Finalidade: detectar sintoma de Greening (HLB) em fruta individual.")
    add_table(doc,
        ["Item", "Especificação"],
        [
            ["Distância", "10 a 30 cm da fruta (na planta ou colhida para foto)"],
            ["Enquadramento", "1 a 2 frutas preenchendo a maior parte do quadro"],
            ["Foco", "Fruta completamente nítida"],
            ["Frutas saudáveis", "Formato regular, coloração uniforme para o estágio de maturação"],
            ["Frutas com Greening", "Formato irregular/assimétrico, coloração heterogênea "
             "(verde misturado com laranja), fruta menor que o normal, casca rugosa ou "
             "manchas esverdeadas em fruta já madura"],
            ["Estágios", "Fotografar frutas verdes, maduras e sobremaduras"],
            ["Quantidade mínima", "~105 saudáveis + ~105 greening = 210 fotos"],
        ])

    # 4. Resumo
    doc.add_heading("4. Resumo de Quantidade", 1)
    add_table(doc,
        ["Conjunto", "Modelo", "Mínimo", "Balanceamento"],
        [
            ["Árvore (copa)", "modelo_arvore", "210 fotos (30/var × 7)", "3 estágios + saudável/doente"],
            ["Folha", "modelo_doenca", "210 fotos", "~105 saudável + ~105 greening"],
            ["Fruta", "modelo_doenca", "210 fotos", "~105 saudável + ~105 greening"],
            ["TOTAL", "—", "630 fotos", "—"],
        ])
    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("Opção enxuta (protótipo mínimo): ").bold = True
    p.add_run(
        "15 fotos/variedade de árvore (105) + 100 folhas + 100 frutas ≈ 305 fotos. "
        "O YOLOv8 usa data augmentation para compensar datasets pequenos."
    ).font.size = Pt(10)

    # 5. Diversidade
    doc.add_heading("5. Diversidade Obrigatória — Checklist de Campo", 1)
    add_paragraph(doc,
        "Para cada saída ao campo, verifique se está cobrindo todos os itens abaixo. "
        "Um dataset sem diversidade resulta em modelo que não generaliza.")
    add_checklist(doc, [
        "Pelo menos 3 horários diferentes (manhã, meio-dia, tarde)",
        "Pelo menos 2 condições de luz (ensolarado e nublado)",
        "Pelo menos 2 ângulos por árvore (frontal e lateral)",
        "Diferentes plantas por variedade (não repetir sempre a mesma árvore)",
        "Frutos nos 3 estágios: verde, maduro, sobremaduro",
        "Árvores saudáveis E árvores com sinais visíveis de problema",
        "Folhas de diferentes alturas da copa (baixo, meio, cima)",
        "Folhas jovens E folhas maduras",
        "Dias diferentes (luz varia por estação e nebulosidade)",
        "Frutas de diferentes tamanhos dentro da mesma variedade",
    ])

    # 6. O que não fazer
    doc.add_heading("6. O que NÃO Fazer", 1)
    add_checklist(doc, [
        "NÃO fotografar sempre a mesma planta (causa overfitting no modelo)",
        "NÃO usar fotos desfocadas, tremidas ou com excesso de sombra",
        "NÃO rotular como 'greening' sem confirmação de agrônomo",
        "NÃO usar filtros, zoom digital excessivo ou HDR automático",
        "NÃO fotografar contra-luz (sol atrás do alvo)",
        "NÃO misturar arquivos de variedades diferentes na mesma pasta",
        "NÃO usar imagens baixadas da internet — apenas fotos de campo originais",
    ])

    # 7. Nomenclatura
    doc.add_heading("7. Nomenclatura e Organização dos Arquivos", 1)

    doc.add_heading("7.1  Fotos de Árvore", 2)
    p = doc.add_paragraph()
    p.add_run("Pasta: ").bold = True
    p.add_run("training/datasets/raw/arvore/{variedade}/").font.size = Pt(10)
    p2 = doc.add_paragraph()
    p2.add_run("Nome: ").bold = True
    p2.add_run("{variedade}_{AAAAMMDD}_{NNN}.jpg  →  ex.: pera_20261201_001.jpg").font.size = Pt(10)
    add_table(doc,
        ["Variedade", "Slug (nome da pasta)"],
        [
            ["Pêra", "pera"],
            ["Valência Americana", "valencia_americana"],
            ["Valência", "valencia"],
            ["Pêra Rio", "pera_rio"],
            ["Natal", "natal"],
            ["Hamlin", "hamlin"],
            ["Folha Murcha", "folha_murcha"],
        ])

    doc.add_heading("7.2  Fotos de Folha e Fruta", 2)
    p = doc.add_paragraph()
    p.add_run("Pasta: ").bold = True
    p.add_run("training/datasets/raw/folha/saudavel/   ou   .../folha/greening/").font.size = Pt(10)
    p2 = doc.add_paragraph()
    p2.add_run("Nome: ").bold = True
    p2.add_run("{saude}_{variedade-ou-nd}_{AAAAMMDD}_{NNN}.jpg").font.size = Pt(10)
    p3 = doc.add_paragraph()
    p3.add_run("Exemplos: ").bold = True
    p3.add_run(
        "greening_pera_20261201_001.jpg  |  saudavel_nd_20261201_001.jpg"
    ).font.size = Pt(10)
    add_paragraph(doc, "Use 'nd' se a variedade da planta com greening for desconhecida.", size=9)

    # 8. Estrutura de pastas
    doc.add_heading("8. Estrutura de Pastas (já criada no projeto)", 1)
    p = doc.add_paragraph()
    r = p.add_run(
        "training/datasets/raw/\n"
        "├── arvore/\n"
        "│   ├── pera/\n"
        "│   ├── valencia_americana/\n"
        "│   ├── valencia/\n"
        "│   ├── pera_rio/\n"
        "│   ├── natal/\n"
        "│   ├── hamlin/\n"
        "│   └── folha_murcha/\n"
        "├── folha/\n"
        "│   ├── saudavel/\n"
        "│   └── greening/\n"
        "└── fruta/\n"
        "    ├── saudavel/\n"
        "    └── greening/"
    )
    r.font.name = "Courier New"
    r.font.size = Pt(9)

    # 9. Checklist de saída
    doc.add_heading("9. Checklist de Saída de Campo", 1)
    add_paragraph(doc, "Imprima esta seção e leve para o campo.")

    doc.add_heading("Antes de sair:", 2)
    add_checklist(doc, [
        "Celular carregado (100%) com mínimo 2 GB livres",
        "Câmera em modo padrão (sem filtros, sem HDR automático)",
        "Este roteiro impresso ou no celular",
        "Lista das variedades disponíveis no pomar",
        "Contato do agrônomo para confirmação de greening",
    ])
    doc.add_heading("No campo — Árvore:", 2)
    add_checklist(doc, [
        "30 fotos da copa por variedade (mínimo 2 ângulos por árvore)",
        "Cobertura: frutos verdes, maduros e sobrematuros",
        "Cobertura: árvores saudáveis e com problemas",
        "Fotos em pelo menos 2 horários e 2 condições de luz",
    ])
    doc.add_heading("No campo — Folha:", 2)
    add_checklist(doc, [
        "~105 fotos de folhas saudáveis (várias variedades, alturas e idades)",
        "~105 fotos de folhas com greening CONFIRMADO",
        "Verificar sintoma assimétrico antes de salvar (amplie no celular)",
        "Confirmar diagnóstico com agrônomo antes de classificar",
    ])
    doc.add_heading("No campo — Fruta:", 2)
    add_checklist(doc, [
        "~105 fotos de frutas saudáveis (vários estágios e variedades)",
        "~105 fotos de frutas com sintoma de greening CONFIRMADO",
        "Cobertura: frutas verdes, maduras e sobremaduras",
    ])
    doc.add_heading("Ao chegar:", 2)
    add_checklist(doc, [
        "Transferir fotos para as pastas corretas do projeto",
        "Verificar nomes dos arquivos (convenção da seção 7)",
        "Fazer backup (HD externo ou nuvem) antes de apagar do celular",
        "Registrar quantidade coletada por variedade/modo",
    ])

    # 10. Referência visual greening
    doc.add_heading("10. Referência Visual — Sintoma de Greening (HLB)", 1)
    add_paragraph(doc,
        "O Huanglongbing (HLB) — Greening — é a doença mais destrutiva da citricultura. "
        "Conheça os sintomas antes de fotografar:")
    add_table(doc,
        ["Órgão", "Sintoma visual", "Como diferenciar de deficiência nutricional"],
        [
            ["Folha",
             "Amarelamento (clorose) ASSIMÉTRICO — um lado da folha mais amarelo que o "
             "outro em relação à nervura central. Manchas irregulares de verde e amarelo.",
             "Deficiência nutricional é SIMÉTRICA (os dois lados iguais)."],
            ["Fruta",
             "Fruta menor, formato assimétrico, coloração irregular (verde em fruta madura), "
             "sementes abortadas e marrons por dentro.",
             "Fruta saudável tem formato regular e coloração uniforme para o estágio."],
            ["Copa",
             "Ramos com folhas amareladas formando 'ilhas' de doença. "
             "Desfolha precoce. Ramos secos (dieback).",
             "Deficiência nutricional afeta a copa inteira de forma uniforme."],
        ])
    doc.add_paragraph()
    add_aviso(doc,
        "Em caso de dúvida sobre o diagnóstico, NÃO rotule a imagem. "
        "Foto sem rótulo pode ser descartada sem dano ao modelo.")

    # Rodapé
    doc.add_paragraph()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("BPSEE  —  Roteiro de Coleta de Dataset  —  v1.0  —  SDD")
    r.font.size = Pt(8)
    r.font.color.rgb = RGBColor(0x99, 0x99, 0x99)

    out = "C:/Projects/BPSEE/BPSEE_Roteiro_Coleta_Dataset.docx"
    doc.save(out)
    print(f"Documento salvo em: {out}")


if __name__ == "__main__":
    build()
