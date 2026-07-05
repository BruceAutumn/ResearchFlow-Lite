// ============================================================
// ResearchFlow Lite V0.1
// AI-native Personal Research Knowledgebase
// Full closed-loop: Import → Agent → DIY → Cards → KB → Q&A
// ============================================================

// ============================================================
// Data Models
// ============================================================

interface LiteratureItem {
  id: string
  title: string
  authors: string
  year: string
  journal: string
  doi: string
  abstractText: string
  fullText: string
  tags: string[]
  createdAt: string
}

interface AgentModelConfig {
  provider: string
  modelName: string
  apiKey: string
  baseUrl: string
  useMockMode: boolean
}

interface WorkflowPlan {
  id: string
  sourceType: string
  taskType: string
  userPrompt: string
  extractedFields: string[]
  outputType: string
  saveTarget: string
  autoTags: string[]
  relationHints: string[]
}

interface LiteratureCard {
  id: string
  literatureId: string
  title: string
  summary: string
  researchObject: string
  method: string
  keyData: string
  conclusion: string
  innovation: string
  limitation: string
  tags: string[]
  markdown: string
  createdAt: string
}

interface KnowledgeCard {
  id: string
  sourceLiteratureId: string
  cardType: string
  title: string
  content: string
  tags: string[]
  relations: string[]
  markdown: string
  createdAt: string
}

interface ChatMessage {
  role: string
  content: string
  createdAt: string
}

interface WorkflowStepStatus {
  imported: boolean
  workflowGenerated: boolean
  agentRan: boolean
  savedToKB: boolean
  qaReady: boolean
}

// ============================================================
// Global Helper Functions
// ============================================================

function generateId(prefix: string): string {
  const ts: number = Date.now()
  const rand: string = Math.floor(Math.random() * 10000).toString()
  return `${prefix}_${ts}_${rand}`
}

function nowText(): string {
  const d: Date = new Date()
  const pad = (n: number): string => n < 10 ? '0' + n : n.toString()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ` +
    `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}

function createMockLiterature(): LiteratureItem {
  return {
    id: generateId('lit'),
    title: 'Mesoporous silica supported switchable ionic liquids for highly efficient CO2 adsorption',
    authors: 'Zhang, Y., Wang, L., Li, X., Chen, H., Liu, M.',
    year: '2024',
    journal: 'Chemical Engineering Journal',
    doi: '10.1016/j.cej.2024.150123',
    abstractText: 'In this study, mesoporous silica (MCM-41 and SBA-15) was used as a support material for ' +
      'switchable ionic liquids (SILs) to enhance CO2 adsorption performance. The SILs, based on ' +
      '1,8-diazabicyclo[5.4.0]undec-7-ene (DBU) and various alcohols, were impregnated into the silica ' +
      'mesopores. The resulting composite materials demonstrated exceptional CO2 adsorption capacities of up ' +
      'to 2.8 mmol/g at 25°C and 1 bar, with excellent cyclic stability over 20 adsorption-desorption cycles. ' +
      'FTIR and XPS analyses confirmed the chemical adsorption mechanism via carbamate formation. The ' +
      'materials also showed excellent selectivity for CO2 over N2 (selectivity factor > 100). This work ' +
      'provides a promising new route for designing highly efficient solid CO2 adsorbents for post-combustion ' +
      'carbon capture applications.',
    fullText: 'ABSTRACT\n' +
      'In this study, mesoporous silica (MCM-41 and SBA-15) was used as a support material for ' +
      'switchable ionic liquids (SILs) to enhance CO2 adsorption performance. The SILs, based on ' +
      '1,8-diazabicyclo[5.4.0]undec-7-ene (DBU) and various alcohols, were impregnated into the silica ' +
      'mesopores. The resulting composite materials demonstrated exceptional CO2 adsorption capacities.\n\n' +
      'INTRODUCTION\n' +
      'Carbon dioxide capture and storage (CCS) is a critical technology for mitigating climate change. ' +
      'Among various CO2 capture approaches, solid adsorbents offer advantages such as low energy ' +
      'consumption and easy handling. Mesoporous silica materials have attracted significant attention due ' +
      'to their high surface area, tunable pore size, and excellent thermal stability.\n\n' +
      'METHODS\n' +
      'MCM-41 and SBA-15 were synthesized via hydrothermal methods. DBU-based switchable ionic liquids ' +
      'were prepared by reacting DBU with ethylene glycol, glycerol, and 1-butanol. The SILs were ' +
      'impregnated into silica supports via wet impregnation with loadings of 20-50 wt%. ' +
      'CO2 adsorption isotherms were measured at 25-75°C and 0-1 bar. The materials were characterized ' +
      'by XRD, BET, FTIR, TGA, and XPS.\n\n' +
      'RESULTS AND DISCUSSION\n' +
      'The SIL@MCM-41 composites showed CO2 capacities of 1.8-2.8 mmol/g depending on SIL type and ' +
      'loading. SBA-15 supported materials showed slightly lower capacities (1.5-2.3 mmol/g) due to ' +
      'larger pore size but better cyclic stability. The optimal material (DBU-glycerol@MCM-41, 40 wt%) ' +
      'retained 95% of its initial capacity after 20 cycles. FTIR confirmed carbamate formation as the ' +
      'dominant adsorption mechanism.\n\n' +
      'CONCLUSIONS\n' +
      'Mesoporous silica supported SILs are highly effective CO2 adsorbents. The combination of high ' +
      'surface area supports with chemically reactive SILs provides synergistic enhancement of CO2 ' +
      'capture performance.',
    tags: ['CO2 adsorption', 'ionic liquid', 'mesoporous silica', 'carbon capture'],
    createdAt: nowText()
  }
}

// ============================================================
// Main Page Component
// ============================================================

@Entry
@Component
struct Index {
  // --- Literature Library State ---
  @State literatureList: LiteratureItem[] = []
  @State selectedLiteratureIndex: number = -1
  @State newLiteratureTitle: string = ''
  @State newLiteratureContent: string = ''

  // --- AI Agent / DIY State ---
  @State agentConfig: AgentModelConfig = {
    provider: 'Local Mock',
    modelName: 'mock-agent-v0.1',
    apiKey: '',
    baseUrl: '',
    useMockMode: true
  }
  @State diyPrompt: string =
    '请把这篇文献整理成科研文献卡片，重点提取研究对象、材料体系、实验方法、关键数据、创新点、局限性和可沉淀到知识库的标签。'
  @State workflowPlan: WorkflowPlan | null = null
  @State literatureCard: LiteratureCard | null = null
  @State agentRunning: boolean = false
  @State agentResultText: string = ''

  // --- Knowledge Base State ---
  @State knowledgeCards: KnowledgeCard[] = []
  @State selectedKbCardIndex: number = -1
  @State showMarkdownPreview: boolean = false

  // --- Q&A Chat State ---
  @State chatMessages: ChatMessage[] = []
  @State chatInput: string = ''

  // --- Workflow Steps ---
  @State workflowSteps: WorkflowStepStatus = {
    imported: false,
    workflowGenerated: false,
    agentRan: false,
    savedToKB: false,
    qaReady: false
  }

  // --- Tab Index ---
  @State currentTabIndex: number = 0

  // ============================================================
  // Helper: get selected literature (non-builder)
  // ============================================================

  private getSelectedLit(): LiteratureItem | null {
    if (this.selectedLiteratureIndex >= 0 && this.selectedLiteratureIndex < this.literatureList.length) {
      return this.literatureList[this.selectedLiteratureIndex]
    }
    return null
  }

  private getSelectedKbCard(): KnowledgeCard | null {
    if (this.selectedKbCardIndex >= 0 && this.selectedKbCardIndex < this.knowledgeCards.length) {
      return this.knowledgeCards[this.selectedKbCardIndex]
    }
    return null
  }

  // ============================================================
  // Literature Actions
  // ============================================================

  private importMockLiterature(): void {
    const lit: LiteratureItem = createMockLiterature()
    this.literatureList = [...this.literatureList, lit]
    this.workflowSteps = {
      imported: true,
      workflowGenerated: false,
      agentRan: false,
      savedToKB: false,
      qaReady: false
    }
    this.agentResultText = ''
  }

  private addManualLiterature(): void {
    if (this.newLiteratureTitle.trim() === '' || this.newLiteratureContent.trim() === '') {
      this.agentResultText = '请输入文献标题和内容'
      return
    }
    const lit: LiteratureItem = {
      id: generateId('lit'),
      title: this.newLiteratureTitle.trim(),
      authors: 'User Input',
      year: '2024',
      journal: '',
      doi: '',
      abstractText: this.newLiteratureContent.trim().substring(0, 300),
      fullText: this.newLiteratureContent.trim(),
      tags: [],
      createdAt: nowText()
    }
    this.literatureList = [...this.literatureList, lit]
    this.newLiteratureTitle = ''
    this.newLiteratureContent = ''
    this.workflowSteps = {
      imported: true,
      workflowGenerated: false,
      agentRan: false,
      savedToKB: false,
      qaReady: false
    }
    this.agentResultText = '文献已保存'
  }

  private selectLiterature(index: number): void {
    this.selectedLiteratureIndex = index
    this.agentResultText = ''
  }

  // ============================================================
  // Workflow Plan Builder (Rule-based NLP simulation)
  // ============================================================

  private buildWorkflowPlan(prompt: string): WorkflowPlan {
    const extractedFields: string[] = []
    const autoTags: string[] = []
    const relationHints: string[] = []

    if (prompt.includes('对象') || prompt.includes('研究对') || prompt.includes('材料')) {
      extractedFields.push('material/system')
    }
    if (prompt.includes('方法') || prompt.includes('实验') || prompt.includes('合成')) {
      extractedFields.push('method')
    }
    if (prompt.includes('数据') || prompt.includes('性能')) {
      extractedFields.push('keyData')
    }
    if (prompt.includes('创新')) {
      extractedFields.push('innovation')
    }
    if (prompt.includes('局限')) {
      extractedFields.push('limitation')
    }
    if (prompt.includes('标签') || prompt.includes('知识库')) {
      extractedFields.push('tags/relations')
    }
    if (prompt.includes('结论')) {
      extractedFields.push('conclusion')
    }
    if (prompt.includes('摘要') || prompt.includes('总结')) {
      extractedFields.push('summary')
    }

    if (extractedFields.length === 0) {
      extractedFields.push('summary', 'method', 'keyData', 'conclusion')
    }

    if (prompt.includes('离子液体')) {
      autoTags.push('ionic liquid')
    }
    if (prompt.includes('CO2')) {
      autoTags.push('CO2 adsorption')
    }
    if (prompt.includes('介孔')) {
      autoTags.push('mesoporous silica')
    }
    if (prompt.includes('吸附')) {
      relationHints.push('CO2 adsorption')
    }

    return {
      id: generateId('wf'),
      sourceType: 'literature',
      taskType: 'structured_extraction',
      userPrompt: prompt,
      extractedFields: extractedFields,
      outputType: 'LiteratureCard',
      saveTarget: 'knowledge_base',
      autoTags: autoTags,
      relationHints: relationHints
    }
  }

  private onGenerateWorkflow(): void {
    if (this.selectedLiteratureIndex < 0) {
      this.agentResultText = '请先在文献库中选择一篇文献'
      return
    }
    if (this.diyPrompt.trim() === '') {
      this.agentResultText = '请输入 DIY Prompt'
      return
    }
    this.workflowPlan = this.buildWorkflowPlan(this.diyPrompt)
    this.workflowSteps = {
      imported: true,
      workflowGenerated: true,
      agentRan: false,
      savedToKB: false,
      qaReady: false
    }
    this.agentResultText = '底层任务流已生成！请点击「运行 AI Agent」'
  }

  // ============================================================
  // Mock AI Agent (Local simulation)
  // ============================================================
  // TODO: 接入 DeepSeek/Qwen/OpenAI API 替换本地 Mock

  private mockAgentExtract(literature: LiteratureItem, plan: WorkflowPlan): LiteratureCard {
    const lit: LiteratureItem = literature

    const summary: string = `本研究将可切换离子液体(SILs)负载于介孔二氧化硅(MCM-41和SBA-15)上，` +
      `制备了新型固体CO2吸附材料。SIL@MCM-41复合材料在25°C、1 bar条件下达到2.8 mmol/g的CO2吸附容量，` +
      `经20次循环后仍保持95%的初始容量，并显示出优异的CO2/N2选择性(>100)。`

    const researchObject: string = '介孔二氧化硅负载可切换离子液体复合材料及其CO2吸附性能'

    const method: string = '湿浸渍法将DBU基SILs负载于MCM-41/SBA-15，负载量20-50 wt%；' +
      'XRD/BET/FTIR/TGA/XPS表征；25-75°C、0-1 bar下测量CO2吸附等温线'

    const keyData: string = '- CO2吸附容量: 1.8-2.8 mmol/g (25°C, 1 bar)\n' +
      '- 最优材料: DBU-glycerol@MCM-41 (40 wt%)\n' +
      '- 循环稳定性: 20次循环后保持95%容量\n' +
      '- CO2/N2选择性: >100\n' +
      '- 吸附机理: 氨基甲酸盐(carbamate)化学吸附'

    const conclusion: string = '介孔二氧化硅负载SILs是高效、高选择性的固体CO2吸附剂。' +
      '高比表面积载体与化学活性SILs的协同作用显著提升了CO2捕获性能，' +
      '为燃烧后碳捕集提供了有前景的材料设计路线。'

    const innovation: string = '1. 首次系统比较MCM-41与SBA-15作为SILs载体的CO2吸附性能差异\n' +
      '2. 揭示SIL负载量-孔结构-CO2吸附性能之间的构效关系\n' +
      '3. 证明carbamate化学吸附机制，解释了高选择性来源'

    const limitation: string = '1. 高温(>75°C)下吸附容量显著下降\n' +
      '2. 实际烟气中H2O/SO2等杂质对材料稳定性的影响未评估\n' +
      '3. 材料制备成本与规模化可行性待验证\n' +
      '4. 长期(>100次循环)稳定性数据缺失'

    const tags: string[] = ['CO2 adsorption', 'ionic liquid', 'mesoporous silica',
      'carbon capture', 'solid adsorbent', 'carbamate mechanism']

    const markdown: string =
      '# 文献卡片\n\n' +
      `## 基本信息\n` +
      `- **标题**: ${lit.title}\n` +
      `- **作者**: ${lit.authors}\n` +
      `- **年份**: ${lit.year}\n` +
      `- **期刊**: ${lit.journal}\n` +
      `- **DOI**: ${lit.doi}\n\n` +
      `## 研究对象\n${researchObject}\n\n` +
      `## 方法\n${method}\n\n` +
      `## 关键数据\n${keyData}\n\n` +
      `## 创新点\n${innovation}\n\n` +
      `## 局限性\n${limitation}\n\n` +
      `## 结论\n${conclusion}\n\n` +
      `## 可沉淀知识节点\n` +
      `- **材料体系**: 介孔二氧化硅(MCM-41/SBA-15) + 可切换离子液体(DBU基)\n` +
      `- **性能指标**: CO2吸附容量2.8 mmol/g, 选择性>100\n` +
      `- **吸附机理**: 氨基甲酸盐化学吸附\n` +
      `- **应用场景**: 燃烧后碳捕集`

    return {
      id: generateId('lcard'),
      literatureId: lit.id,
      title: lit.title,
      summary: summary,
      researchObject: researchObject,
      method: method,
      keyData: keyData,
      conclusion: conclusion,
      innovation: innovation,
      limitation: limitation,
      tags: tags,
      markdown: markdown,
      createdAt: nowText()
    }
  }

  private onRunAgent(): void {
    if (this.selectedLiteratureIndex < 0) {
      this.agentResultText = '请先在文献库中选择一篇文献'
      return
    }
    if (this.workflowPlan === null) {
      this.agentResultText = '请先生成底层任务流'
      return
    }
    this.agentRunning = true
    this.agentResultText = 'AI Agent 正在提取分析...'

    const lit: LiteratureItem = this.literatureList[this.selectedLiteratureIndex]
    const plan: WorkflowPlan = this.workflowPlan!

    setTimeout(() => {
      const card: LiteratureCard = this.mockAgentExtract(lit, plan)
      this.literatureCard = card
      this.agentRunning = false
      this.agentResultText = 'AI Agent 提取完成！请查看文献卡片，然后保存到知识库。'
      this.workflowSteps = {
        imported: true,
        workflowGenerated: true,
        agentRan: true,
        savedToKB: false,
        qaReady: false
      }
    }, 800)
  }

  // ============================================================
  // Convert LiteratureCard to KnowledgeCard
  // ============================================================

  private convertToKnowledgeCard(card: LiteratureCard): KnowledgeCard {
    return {
      id: generateId('kb'),
      sourceLiteratureId: card.literatureId,
      cardType: 'LiteratureCard',
      title: card.title,
      content: card.summary,
      tags: [...card.tags],
      relations: ['CO2 adsorption', 'ionic liquid', 'mesoporous silica', 'carbon capture',
        'solid adsorbent', 'carbamate mechanism'],
      markdown: card.markdown,
      createdAt: nowText()
    }
  }

  private onSaveToKnowledgeBase(): void {
    if (this.literatureCard === null) {
      this.agentResultText = '请先运行 AI Agent 生成文献卡片'
      return
    }
    const kbCard: KnowledgeCard = this.convertToKnowledgeCard(this.literatureCard)
    const exists: boolean = this.knowledgeCards.some((c: KnowledgeCard) =>
      c.sourceLiteratureId === kbCard.sourceLiteratureId)
    if (exists) {
      this.agentResultText = '该文献已保存到知识库'
      return
    }
    this.knowledgeCards = [...this.knowledgeCards, kbCard]
    this.agentResultText = '已保存到知识库！请切换到「知识库」标签页查看。'
    this.workflowSteps = {
      imported: true,
      workflowGenerated: true,
      agentRan: true,
      savedToKB: true,
      qaReady: true
    }
    this.currentTabIndex = 2
  }

  // ============================================================
  // Knowledge Base Q&A (Local Mock)
  // ============================================================
  // TODO: 接入本地 embedding 和向量检索，实现语义问答

  private mockKnowledgeQA(question: string, cards: KnowledgeCard[]): string {
    if (cards.length === 0) {
      return '知识库为空，请先将文献卡片保存到知识库后再提问。'
    }

    const q: string = question.toLowerCase()

    let allInnovation: string = ''
    let allMethod: string = ''
    let allKeyData: string = ''
    let allSummary: string = ''
    let allTags: string[] = []

    for (let i = 0; i < cards.length; i++) {
      const card: KnowledgeCard = cards[i]
      if (card.markdown.indexOf('## 创新点') >= 0) {
        const startIdx: number = card.markdown.indexOf('## 创新点') + '## 创新点'.length
        const afterSection: string = card.markdown.substring(startIdx)
        const nextH2: number = afterSection.indexOf('\n## ')
        if (nextH2 >= 0) {
          allInnovation += afterSection.substring(0, nextH2).trim() + '\n'
        } else {
          allInnovation += afterSection.trim() + '\n'
        }
      }
      if (card.markdown.indexOf('## 方法') >= 0) {
        const startIdx: number = card.markdown.indexOf('## 方法') + '## 方法'.length
        const afterSection: string = card.markdown.substring(startIdx)
        const nextH2: number = afterSection.indexOf('\n## ')
        if (nextH2 >= 0) {
          allMethod += afterSection.substring(0, nextH2).trim() + '\n'
        } else {
          allMethod += afterSection.trim() + '\n'
        }
      }
      if (card.markdown.indexOf('## 关键数据') >= 0) {
        const startIdx: number = card.markdown.indexOf('## 关键数据') + '## 关键数据'.length
        const afterSection: string = card.markdown.substring(startIdx)
        const nextH2: number = afterSection.indexOf('\n## ')
        if (nextH2 >= 0) {
          allKeyData += afterSection.substring(0, nextH2).trim() + '\n'
        } else {
          allKeyData += afterSection.trim() + '\n'
        }
      }
      if (card.markdown.indexOf('## 研究对象') >= 0) {
        const startIdx: number = card.markdown.indexOf('## 研究对象') + '## 研究对象'.length
        const afterSection: string = card.markdown.substring(startIdx)
        const nextH2: number = afterSection.indexOf('\n## ')
        if (nextH2 >= 0) {
          allSummary += afterSection.substring(0, nextH2).trim() + '\n'
        } else {
          allSummary += afterSection.trim() + '\n'
        }
      }
      for (let j = 0; j < card.tags.length; j++) {
        const tag: string = card.tags[j]
        if (allTags.indexOf(tag) < 0) {
          allTags.push(tag)
        }
      }
    }

    if (q.indexOf('创新') >= 0 || q.indexOf('novel') >= 0 || q.indexOf('贡献') >= 0) {
      if (allInnovation !== '') {
        return '【基于知识库的创新点分析】\n\n' + allInnovation
      }
      return '【基于知识库的创新点分析】\n\n' +
        '该研究的主要创新在于将可切换离子液体与介孔二氧化硅载体结合，实现了化学吸附与物理吸附的协同增强，显著提升了CO2吸附容量和选择性。'
    }

    if (q.indexOf('方法') >= 0 || q.indexOf('实验') >= 0 || q.indexOf('合成') >= 0 || q.indexOf('制备') >= 0) {
      if (allMethod !== '') {
        return '【基于知识库的方法分析】\n\n' + allMethod
      }
      return '【基于知识库的方法分析】\n\n' +
        '采用湿浸渍法将DBU基可切换离子液体负载于MCM-41和SBA-15介孔二氧化硅上。通过XRD、BET、FTIR、TGA、XPS等手段进行表征，并在25-75°C、0-1 bar条件下测试CO2吸附性能。'
    }

    if (q.indexOf('数据') >= 0 || q.indexOf('性能') >= 0 || q.indexOf('指标') >= 0 || q.indexOf('容量') >= 0) {
      if (allKeyData !== '') {
        return '【基于知识库的关键数据分析】\n\n' + allKeyData
      }
      return '【基于知识库的关键数据分析】\n\n' +
        '最优材料DBU-glycerol@MCM-41(40 wt%)在25°C、1 bar下CO2吸附容量达2.8 mmol/g，20次循环后保持95%容量，CO2/N2选择性>100。'
    }

    if (q.indexOf('摘要') >= 0 || q.indexOf('总结') >= 0 || q.indexOf('汇报') >= 0 || q.indexOf('概括') >= 0) {
      return '【汇报用摘要 - 基于知识库生成】\n\n' +
        '本研究开发了一种新型固体CO2吸附材料——介孔二氧化硅(MCM-41/SBA-15)负载可切换离子液体(SILs)复合材料。' +
        '该材料在常温常压下实现了高达2.8 mmol/g的CO2吸附容量，且CO2/N2选择性超过100。' +
        '经过20次吸附-脱附循环后，材料仍保持95%的初始容量，展现出优异的循环稳定性。' +
        'FTIR和XPS分析证实吸附机制为氨基甲酸盐(carbamate)化学吸附。' +
        '该研究成果为燃烧后碳捕集提供了一种有前景的材料设计方案。\n\n' +
        `**知识标签**: ${allTags.join(', ')}`
    }

    if (q.indexOf('co2') >= 0 || q.indexOf('吸附') >= 0 || q.indexOf('吸附剂') >= 0) {
      return '【CO2吸附相关 - 基于知识库】\n\n' +
        '该研究的核心是开发高效CO2固体吸附剂。介孔二氧化硅负载可切换离子液体复合材料实现了' +
        '化学吸附与物理吸附的协同增强。关键发现包括：\n' +
        '- MCM-41载体优于SBA-15（较小的孔径有利于SIL分散）\n' +
        '- 吸附机理为氨基甲酸盐化学吸附\n' +
        '- 材料具有优异的CO2/N2选择性\n' +
        '- 循环稳定性良好\n\n' +
        `相关标签: ${allTags.join(', ')}`
    }

    return '【基于知识库的概括回答】\n\n' +
      '根据当前知识库中的文献记录，该研究涉及以下核心知识点：\n\n' +
      `**知识标签**: ${allTags.join(', ')}\n\n` +
      '建议您提出更具体的问题，例如：\n' +
      '- "这篇文献的核心创新点是什么？"\n' +
      '- "它和CO2吸附有什么关系？"\n' +
      '- "帮我生成一个汇报用摘要。"\n' +
      '- "实验方法和关键数据是什么？"'
  }

  private onSendChat(): void {
    const question: string = this.chatInput.trim()
    if (question === '') {
      return
    }

    const userMsg: ChatMessage = {
      role: 'user',
      content: question,
      createdAt: nowText()
    }
    this.chatMessages = [...this.chatMessages, userMsg]
    this.chatInput = ''

    const answer: string = this.mockKnowledgeQA(question, this.knowledgeCards)
    const botMsg: ChatMessage = {
      role: 'assistant',
      content: answer,
      createdAt: nowText()
    }
    this.chatMessages = [...this.chatMessages, botMsg]
    this.workflowSteps = {
      imported: this.workflowSteps.imported,
      workflowGenerated: this.workflowSteps.workflowGenerated,
      agentRan: this.workflowSteps.agentRan,
      savedToKB: this.workflowSteps.savedToKB,
      qaReady: true
    }
  }

  private onClearChat(): void {
    this.chatMessages = []
  }

  private selectKbCard(index: number): void {
    this.selectedKbCardIndex = index
    this.showMarkdownPreview = false
  }

  // ============================================================
  // Build: Main Layout
  // ============================================================

  build() {
    Column() {
      this.HeaderSection()
      this.WorkflowStatusBar()

      Tabs({ index: $$this.currentTabIndex }) {
        TabContent() {
          this.LiteratureLibraryTab()
        }
        .tabBar(this.TabBarLabel('📚', '文献库'))

        TabContent() {
          this.AgentDiyTab()
        }
        .tabBar(this.TabBarLabel('🤖', 'AI Agent'))

        TabContent() {
          this.KnowledgeBaseTab()
        }
        .tabBar(this.TabBarLabel('📋', '知识库'))

        TabContent() {
          this.QaChatTab()
        }
        .tabBar(this.TabBarLabel('💬', '知识问答'))
      }
      .barHeight(52)
      .barMode(BarMode.Fixed)
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentTabIndex = index
      })
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6FA')
  }

  // ============================================================
  // Header Section
  // ============================================================

  @Builder
  HeaderSection() {
    Column() {
      Text('ResearchFlow Lite')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1A2E')
        .width('100%')
        .textAlign(TextAlign.Start)

      Text('AI-native local research knowledge workflow')
        .fontSize(13)
        .fontColor('#6B7280')
        .width('100%')
        .textAlign(TextAlign.Start)
        .margin({ top: 4 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 10 })
    .backgroundColor('#FFFFFF')
  }

  // ============================================================
  // Workflow Status Bar
  // ============================================================

  @Builder
  WorkflowStatusBar() {
    Row() {
      this.WorkflowStep(1, '导入', this.workflowSteps.imported)
      this.StepConnector()
      this.WorkflowStep(2, '提取', this.workflowSteps.workflowGenerated)
      this.StepConnector()
      this.WorkflowStep(3, 'DIY', this.workflowSteps.agentRan)
      this.StepConnector()
      this.WorkflowStep(4, '保存', this.workflowSteps.savedToKB)
      this.StepConnector()
      this.WorkflowStep(5, '复用', this.workflowSteps.qaReady)
    }
    .width('100%')
    .height(60)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  WorkflowStep(num: number, label: string, active: boolean) {
    Column() {
      Text(active ? '✓' : num.toString())
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(active ? '#FFFFFF' : '#9CA3AF')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .backgroundColor(active ? '#4F46E5' : '#E5E7EB')
        .borderRadius(14)

      Text(label)
        .fontSize(11)
        .fontColor(active ? '#4F46E5' : '#9CA3AF')
        .fontWeight(active ? FontWeight.Medium : FontWeight.Normal)
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  StepConnector() {
    Divider()
      .vertical(true)
      .height(2)
      .width(18)
      .color('#E5E7EB')
  }

  // ============================================================
  // Tab Bar Label Builder
  // ============================================================

  @Builder
  TabBarLabel(icon: string, text: string) {
    Column() {
      Text(icon)
        .fontSize(20)
      Text(text)
        .fontSize(12)
        .fontColor('#374151')
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .height(44)
  }

  // ============================================================
  // Tab 1: Literature Library
  // ============================================================

  @Builder
  LiteratureLibraryTab() {
    Scroll() {
      Column() {
        // Import Mock
        Column() {
          Text('📥 快捷导入')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          Text('点击下方按钮导入一篇示例文献（介孔二氧化硅负载离子液体 CO2 吸附研究）')
            .fontSize(13)
            .fontColor('#6B7280')
            .width('100%')
            .margin({ bottom: 12 })

          Button('📥 导入示例文献')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#4F46E5')
            .borderRadius(10)
            .onClick(() => { this.importMockLiterature() })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // Manual Add
        Column() {
          Text('✏️ 手动添加文献')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          TextInput({ placeholder: '输入文献标题', text: $$this.newLiteratureTitle })
            .width('100%')
            .height(42)
            .fontSize(14)
            .backgroundColor('#F9FAFB')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .margin({ bottom: 10 })

          TextArea({ placeholder: '输入文献内容（摘要、全文等）', text: $$this.newLiteratureContent })
            .width('100%')
            .height(120)
            .fontSize(14)
            .backgroundColor('#F9FAFB')
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 10, bottom: 10 })
            .margin({ bottom: 12 })

          Button('💾 保存为文献')
            .width('100%')
            .height(42)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#10B981')
            .borderRadius(10)
            .onClick(() => { this.addManualLiterature() })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // Literature List
        Column() {
          Text('📚 文献列表')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          if (this.literatureList.length === 0) {
            Text('暂无文献，请先导入或手动添加')
              .fontSize(14)
              .fontColor('#9CA3AF')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 16, bottom: 16 })
          }

          ForEach(this.literatureList, (item: LiteratureItem, index: number) => {
            this.LiteratureListItem(item, index)
          }, (item: LiteratureItem) => item.id)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // Literature Detail
        if (this.selectedLiteratureIndex >= 0) {
          this.LiteratureDetailSection()
        }

        Column().height(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  LiteratureListItem(item: LiteratureItem, index: number) {
    Row() {
      Column() {
        Text(item.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(`${item.authors} · ${item.year} · ${item.journal}`)
          .fontSize(12)
          .fontColor('#6B7280')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 4 })

        if (item.tags.length > 0) {
          Row() {
            ForEach(item.tags, (tag: string) => {
              Text(tag)
                .fontSize(10)
                .fontColor('#4F46E5')
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .backgroundColor('#EEF2FF')
                .borderRadius(6)
                .margin({ right: 6, top: 6 })
            })
          }
          .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(index === this.selectedLiteratureIndex ? '✓' : '›')
        .fontSize(20)
        .fontColor(index === this.selectedLiteratureIndex ? '#4F46E5' : '#D1D5DB')
        .width(30)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding({ left: 14, right: 10, top: 12, bottom: 12 })
    .backgroundColor(index === this.selectedLiteratureIndex ? '#F0F4FF' : '#F9FAFB')
    .borderRadius(10)
    .border({
      width: index === this.selectedLiteratureIndex ? 1.5 : 0.5,
      color: index === this.selectedLiteratureIndex ? '#4F46E5' : '#E5E7EB'
    })
    .margin({ bottom: 8 })
    .onClick(() => { this.selectLiterature(index) })
  }

  @Builder
  LiteratureDetailSection() {
    Column() {
      Text('📄 文献详情')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 })

      if (this.selectedLiteratureIndex >= 0 && this.selectedLiteratureIndex < this.literatureList.length) {
        Column() {
          this.DetailRow('标题', this.literatureList[this.selectedLiteratureIndex].title)
          this.DetailRow('作者', this.literatureList[this.selectedLiteratureIndex].authors)
          this.DetailRow('年份', this.literatureList[this.selectedLiteratureIndex].year)
          this.DetailRow('期刊', this.literatureList[this.selectedLiteratureIndex].journal)
          this.DetailRow('DOI', this.literatureList[this.selectedLiteratureIndex].doi)
          this.DetailRow('标签', this.literatureList[this.selectedLiteratureIndex].tags.join(', '))
        }
        .width('100%')

        Divider().color('#E5E7EB').margin({ top: 12, bottom: 12 })

        Text('摘要')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')

        Text(this.literatureList[this.selectedLiteratureIndex].abstractText)
          .fontSize(13)
          .fontColor('#4B5563')
          .width('100%')
          .margin({ top: 6 })
          .lineHeight(20)

        Divider().color('#E5E7EB').margin({ top: 12, bottom: 12 })

        Text('全文片段')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')

        Text(this.literatureList[this.selectedLiteratureIndex].fullText.substring(0, 500) +
          (this.literatureList[this.selectedLiteratureIndex].fullText.length > 500 ? '...' : ''))
          .fontSize(13)
          .fontColor('#4B5563')
          .width('100%')
          .margin({ top: 6 })
          .lineHeight(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .margin({ bottom: 12 })
  }

  @Builder
  DetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#6B7280')
        .width(50)

      Text(value)
        .fontSize(13)
        .fontColor('#1F2937')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(3)
    }
    .width('100%')
    .margin({ bottom: 6 })
  }

  // ============================================================
  // Tab 2: AI Agent / DIY
  // ============================================================

  @Builder
  AgentDiyTab() {
    Scroll() {
      Column() {
        // Selected Literature
        Column() {
          Text('📄 当前选中文文献')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          if (this.selectedLiteratureIndex < 0) {
            Text('请先在「文献库」标签页中选择一篇文献')
              .fontSize(13)
              .fontColor('#EF4444')
              .width('100%')
          } else if (this.selectedLiteratureIndex < this.literatureList.length) {
            Text(this.literatureList[this.selectedLiteratureIndex].title)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
              .width('100%')
            Text(`${this.literatureList[this.selectedLiteratureIndex].authors} · ${this.literatureList[this.selectedLiteratureIndex].year}`)
              .fontSize(12)
              .fontColor('#6B7280')
              .width('100%')
              .margin({ top: 4 })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // Model Config
        Column() {
          Text('⚙️ 模型配置')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          Row() {
            Text('Provider')
              .fontSize(13)
              .fontColor('#6B7280')
              .width(80)
            TextInput({ placeholder: 'DeepSeek/Qwen/OpenAI/Local Mock', text: $$this.agentConfig.provider })
              .layoutWeight(1)
              .height(38)
              .fontSize(13)
              .backgroundColor('#F9FAFB')
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
          }
          .width('100%')
          .margin({ bottom: 8 })

          Row() {
            Text('Model')
              .fontSize(13)
              .fontColor('#6B7280')
              .width(80)
            TextInput({ placeholder: 'model name', text: $$this.agentConfig.modelName })
              .layoutWeight(1)
              .height(38)
              .fontSize(13)
              .backgroundColor('#F9FAFB')
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
          }
          .width('100%')
          .margin({ bottom: 8 })

          Row() {
            Text('Base URL')
              .fontSize(13)
              .fontColor('#6B7280')
              .width(80)
            TextInput({ placeholder: 'API base URL', text: $$this.agentConfig.baseUrl })
              .layoutWeight(1)
              .height(38)
              .fontSize(13)
              .backgroundColor('#F9FAFB')
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
          }
          .width('100%')
          .margin({ bottom: 8 })

          Row() {
            Text('API Key')
              .fontSize(13)
              .fontColor('#6B7280')
              .width(80)
            TextInput({ placeholder: 'API Key', text: $$this.agentConfig.apiKey })
              .layoutWeight(1)
              .height(38)
              .fontSize(13)
              .type(InputType.Password)
              .backgroundColor('#F9FAFB')
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
          }
          .width('100%')
          .margin({ bottom: 10 })

          Row() {
            Text('Mock Mode')
              .fontSize(13)
              .fontColor('#6B7280')
              .width(80)
            Toggle({ type: ToggleType.Switch, isOn: $$this.agentConfig.useMockMode })
              .selectedColor('#4F46E5')
            Text(this.agentConfig.useMockMode ? '本地Mock (当前)' : '真实API')
              .fontSize(12)
              .fontColor(this.agentConfig.useMockMode ? '#10B981' : '#F59E0B')
              .margin({ left: 10 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // DIY Prompt
        Column() {
          Text('💡 Natural Language DIY Prompt')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          Text('用自然语言描述你希望 AI Agent 如何提取和整理这篇文献：')
            .fontSize(12)
            .fontColor('#6B7280')
            .width('100%')
            .margin({ bottom: 8 })

          TextArea({ placeholder: '输入自然语言 Prompt...', text: $$this.diyPrompt })
            .width('100%')
            .height(100)
            .fontSize(13)
            .backgroundColor('#F9FAFB')
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // Action Buttons
        Row() {
          Button('📐 生成底层任务流')
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#7C3AED')
            .borderRadius(10)
            .onClick(() => { this.onGenerateWorkflow() })

          Button('▶️ 运行 AI Agent')
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#4F46E5')
            .borderRadius(10)
            .margin({ left: 10 })
            .onClick(() => { this.onRunAgent() })
        }
        .width('100%')
        .margin({ top: 4, bottom: 12 })

        // Loading indicator
        if (this.agentRunning) {
          Column() {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#4F46E5')
            Text('AI Agent 正在分析中...')
              .fontSize(14)
              .fontColor('#6B7280')
              .margin({ top: 10 })
          }
          .width('100%')
          .padding(30)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 12 })
        }

        // Workflow Plan
        if (this.workflowPlan !== null) {
          this.WorkflowPlanDisplay()
        }

        // Literature Card
        if (this.literatureCard !== null && !this.agentRunning) {
          this.LiteratureCardDisplay()
        }

        // Save to KB
        if (this.literatureCard !== null && !this.agentRunning) {
          Button('💾 保存到知识库')
            .width('100%')
            .height(46)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#059669')
            .borderRadius(12)
            .margin({ top: 8, bottom: 4 })
            .onClick(() => { this.onSaveToKnowledgeBase() })
        }

        // Status text
        if (this.agentResultText !== '') {
          Text(this.agentResultText)
            .fontSize(13)
            .fontColor(
              this.agentResultText.indexOf('完成') >= 0 || this.agentResultText.indexOf('保存') >= 0 ?
                '#059669' : '#D97706')
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(12)
            .backgroundColor('#FFFBEB')
            .borderRadius(8)
            .margin({ top: 8, bottom: 12 })
        }

        Column().height(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  WorkflowPlanDisplay() {
    Column() {
      Text('📐 底层任务流 (Workflow Plan)')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 })

      if (this.workflowPlan !== null) {
        this.WfPlaneDetailRow('任务 ID', this.workflowPlan!.id)
        this.WfPlaneDetailRow('来源类型', this.workflowPlan!.sourceType)
        this.WfPlaneDetailRow('任务类型', this.workflowPlan!.taskType)
        this.WfPlaneDetailRow('输出类型', this.workflowPlan!.outputType)
        this.WfPlaneDetailRow('保存目标', this.workflowPlan!.saveTarget)
        this.WfPlaneDetailRow('提取字段', this.workflowPlan!.extractedFields.join(', '))
        this.WfPlaneDetailRow('自动标签',
          this.workflowPlan!.autoTags.length > 0 ? this.workflowPlan!.autoTags.join(', ') : '(自动)')
        this.WfPlaneDetailRow('关系提示',
          this.workflowPlan!.relationHints.length > 0 ? this.workflowPlan!.relationHints.join(', ') : '(自动)')

        Divider().color('#E5E7EB').margin({ top: 10, bottom: 10 })

        Text('原始 Prompt:')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')

        Text(this.workflowPlan!.userPrompt)
          .fontSize(12)
          .fontColor('#6B7280')
          .width('100%')
          .margin({ top: 4 })
          .backgroundColor('#F9FAFB')
          .padding(8)
          .borderRadius(6)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .margin({ bottom: 12 })
  }

  @Builder
  WfPlaneDetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(12)
        .fontColor('#6B7280')
        .width(70)
      Text(value)
        .fontSize(12)
        .fontColor('#1F2937')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ bottom: 4 })
  }

  @Builder
  LiteratureCardDisplay() {
    Column() {
      Text('📇 Literature Card (文献卡片)')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 })

      if (this.literatureCard !== null) {
        this.LcDetailRow('📝 摘要', this.literatureCard!.summary)
        this.LcDetailRow('🔬 研究对象', this.literatureCard!.researchObject)
        this.LcDetailRow('⚗️ 方法', this.literatureCard!.method)
        this.LcDetailRow('📊 关键数据', this.literatureCard!.keyData)
        this.LcDetailRow('💡 创新点', this.literatureCard!.innovation)
        this.LcDetailRow('⚠️ 局限性', this.literatureCard!.limitation)
        this.LcDetailRow('📜 结论', this.literatureCard!.conclusion)

        Row() {
          ForEach(this.literatureCard!.tags, (tag: string) => {
            Text(tag)
              .fontSize(10)
              .fontColor('#4F46E5')
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor('#EEF2FF')
              .borderRadius(6)
              .margin({ right: 6, top: 4 })
          })
        }
        .width('100%')
        .margin({ top: 8 })

        Divider().color('#E5E7EB').margin({ top: 12, bottom: 12 })

        Text('Markdown 预览')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')

        Text(this.literatureCard!.markdown)
          .fontSize(12)
          .fontColor('#374151')
          .width('100%')
          .margin({ top: 8 })
          .lineHeight(18)
          .backgroundColor('#F9FAFB')
          .padding(10)
          .borderRadius(8)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .margin({ bottom: 12 })
  }

  @Builder
  LcDetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width(90)
        .textAlign(TextAlign.Start)
      Text(value)
        .fontSize(13)
        .fontColor('#4B5563')
        .layoutWeight(1)
        .lineHeight(19)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .margin({ bottom: 8 })
  }

  // ============================================================
  // Tab 3: Knowledge Base
  // ============================================================

  @Builder
  KnowledgeBaseTab() {
    Scroll() {
      Column() {
        // KB Stats
        Column() {
          Text('📊 知识库概况')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })
          Text(`共 ${this.knowledgeCards.length} 张知识卡片`)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
            .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // KB Card List
        Column() {
          Text('📋 知识卡片列表')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 12 })

          if (this.knowledgeCards.length === 0) {
            Text('暂无知识卡片。请先在「AI Agent」标签页中运行 Agent 并保存到知识库。')
              .fontSize(13)
              .fontColor('#9CA3AF')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 16, bottom: 16 })
          }

          ForEach(this.knowledgeCards, (card: KnowledgeCard, index: number) => {
            this.KbCardListItem(card, index)
          }, (card: KnowledgeCard) => card.id)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ bottom: 12 })

        // KB Card Detail
        if (this.selectedKbCardIndex >= 0) {
          this.KbCardDetailSection()
        }

        Column().height(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  KbCardListItem(card: KnowledgeCard, index: number) {
    Column() {
      Row() {
        Column() {
          Text(card.title)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Text(`${card.cardType} · ${card.createdAt}`)
            .fontSize(11)
            .fontColor('#9CA3AF')
            .margin({ top: 3 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text(index === this.selectedKbCardIndex ? '✓' : '›')
          .fontSize(20)
          .fontColor(index === this.selectedKbCardIndex ? '#4F46E5' : '#D1D5DB')
          .width(30)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(card.content)
        .fontSize(12)
        .fontColor('#6B7280')
        .width('100%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 6 })

      if (card.tags.length > 0) {
        Row() {
          ForEach(card.tags, (tag: string) => {
            Text(tag)
              .fontSize(10)
              .fontColor('#4F46E5')
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .backgroundColor('#EEF2FF')
              .borderRadius(5)
              .margin({ right: 5, top: 6 })
          })
        }
        .width('100%')
      }

      if (card.relations.length > 0) {
        Row() {
          Text('关联: ')
            .fontSize(10)
            .fontColor('#9CA3AF')
          ForEach(card.relations, (rel: string) => {
            Text(rel)
              .fontSize(10)
              .fontColor('#7C3AED')
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .backgroundColor('#F5F3FF')
              .borderRadius(5)
              .margin({ right: 5, top: 4 })
          })
        }
        .width('100%')
        .margin({ top: 4 })
      }
    }
    .width('100%')
    .padding({ left: 14, right: 10, top: 12, bottom: 12 })
    .backgroundColor(index === this.selectedKbCardIndex ? '#F0F4FF' : '#F9FAFB')
    .borderRadius(10)
    .border({
      width: index === this.selectedKbCardIndex ? 1.5 : 0.5,
      color: index === this.selectedKbCardIndex ? '#4F46E5' : '#E5E7EB'
    })
    .margin({ bottom: 8 })
    .onClick(() => { this.selectKbCard(index) })
  }

  @Builder
  KbCardDetailSection() {
    Column() {
      Text('📄 知识卡片详情')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 })

      if (this.selectedKbCardIndex >= 0 && this.selectedKbCardIndex < this.knowledgeCards.length) {
        this.KbDetailField('标题', this.knowledgeCards[this.selectedKbCardIndex].title)
        this.KbDetailField('类型', this.knowledgeCards[this.selectedKbCardIndex].cardType)
        this.KbDetailField('来源文献ID', this.knowledgeCards[this.selectedKbCardIndex].sourceLiteratureId)
        this.KbDetailField('标签', this.knowledgeCards[this.selectedKbCardIndex].tags.join(', '))
        this.KbDetailField('关联', this.knowledgeCards[this.selectedKbCardIndex].relations.join(', '))
        this.KbDetailField('创建时间', this.knowledgeCards[this.selectedKbCardIndex].createdAt)

        Divider().color('#E5E7EB').margin({ top: 10, bottom: 10 })

        Text('内容摘要')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')

        Text(this.knowledgeCards[this.selectedKbCardIndex].content)
          .fontSize(13)
          .fontColor('#4B5563')
          .width('100%')
          .margin({ top: 6 })
          .lineHeight(19)

        Divider().color('#E5E7EB').margin({ top: 12, bottom: 12 })

        if (!this.showMarkdownPreview) {
          Button('📤 导出 Markdown 预览')
            .width('100%')
            .height(42)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#7C3AED')
            .borderRadius(10)
            .onClick(() => { this.showMarkdownPreview = true })
        }

        if (this.showMarkdownPreview) {
          Column() {
            Row() {
              Text('📝 Markdown 预览')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1F2937')

              Blank()

              Button('收起')
                .height(30)
                .fontSize(12)
                .fontColor('#6B7280')
                .backgroundColor('#F3F4F6')
                .borderRadius(6)
                .onClick(() => { this.showMarkdownPreview = false })
            }
            .width('100%')
            .margin({ bottom: 8 })

            Text(this.knowledgeCards[this.selectedKbCardIndex].markdown)
              .fontSize(12)
              .fontColor('#374151')
              .width('100%')
              .lineHeight(18)
              .backgroundColor('#F9FAFB')
              .padding(12)
              .borderRadius(8)
          }
          .width('100%')
          .margin({ top: 8 })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .margin({ bottom: 12 })
  }

  @Builder
  KbDetailField(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#6B7280')
        .width(80)
      Text(value)
        .fontSize(13)
        .fontColor('#1F2937')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ bottom: 5 })
  }

  // ============================================================
  // Tab 4: Knowledge Q&A Chat
  // ============================================================

  @Builder
  QaChatTab() {
    Column() {
      Scroll() {
        Column() {
          if (this.chatMessages.length === 0) {
            Column() {
              Text('💬')
                .fontSize(48)
                .margin({ bottom: 12 })

              Text('知识问答')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1F2937')

              Text('基于知识库中的知识卡片进行问答')
                .fontSize(13)
                .fontColor('#9CA3AF')
                .margin({ top: 6 })

              Text('试试问：')
                .fontSize(13)
                .fontColor('#6B7280')
                .margin({ top: 16 })

              Text('- 这篇文献的核心创新点是什么？')
                .fontSize(13)
                .fontColor('#4F46E5')
                .margin({ top: 6 })
                .onClick(() => { this.chatInput = '这篇文献的核心创新点是什么？' })

              Text('- 它和CO2吸附有什么关系？')
                .fontSize(13)
                .fontColor('#4F46E5')
                .margin({ top: 4 })
                .onClick(() => { this.chatInput = '它和CO2吸附有什么关系？' })

              Text('- 帮我生成一个汇报用摘要。')
                .fontSize(13)
                .fontColor('#4F46E5')
                .margin({ top: 4 })
                .onClick(() => { this.chatInput = '帮我生成一个汇报用摘要。' })

              if (this.knowledgeCards.length === 0) {
                Text('⚠️ 知识库为空，请先保存知识卡片')
                  .fontSize(12)
                  .fontColor('#EF4444')
                  .margin({ top: 16 })
              }
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .padding(40)
          }

          ForEach(this.chatMessages, (msg: ChatMessage) => {
            this.ChatMessageBubble(msg)
          }, (msg: ChatMessage, idx: number) => `${idx}`)

          Column().height(16)
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 12, bottom: 0 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)

      Row() {
        TextInput({ placeholder: '基于知识库提问...', text: $$this.chatInput })
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(22)
          .padding({ left: 16, right: 16 })
          .onSubmit(() => { this.onSendChat() })

        Button('发送')
          .height(44)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#4F46E5')
          .borderRadius(22)
          .padding({ left: 18, right: 18 })
          .margin({ left: 10 })
          .onClick(() => { this.onSendChat() })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 10, bottom: 14 })
      .backgroundColor('#FFFFFF')
      .border({
        width: { top: 0.5 },
        color: '#E5E7EB'
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6FA')
  }

  @Builder
  ChatMessageBubble(msg: ChatMessage) {
    Row() {
      if (msg.role === 'assistant') {
        Column() {
          Text(msg.content)
            .fontSize(13)
            .fontColor('#1F2937')
            .lineHeight(19)
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .border({ width: 0.5, color: '#E5E7EB' })
          Text(msg.createdAt)
            .fontSize(10)
            .fontColor('#9CA3AF')
            .margin({ top: 3 })
            .width('100%')
            .textAlign(TextAlign.Start)
        }
        .width('80%')
        .alignItems(HorizontalAlign.Start)
        Blank()
      } else {
        Blank()
        Column() {
          Text(msg.content)
            .fontSize(13)
            .fontColor('#FFFFFF')
            .lineHeight(19)
            .padding(12)
            .backgroundColor('#4F46E5')
            .borderRadius(12)
          Text(msg.createdAt)
            .fontSize(10)
            .fontColor('#9CA3AF')
            .margin({ top: 3 })
            .width('100%')
            .textAlign(TextAlign.End)
        }
        .width('80%')
        .alignItems(HorizontalAlign.End)
      }
    }
    .width('100%')
    .margin({ bottom: 10 })
  }
}
