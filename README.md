> **Código-fonte completo:** baixe o arquivo `cabe-no-bolso.zip` deste repositório e extraia (botão direito → Extrair tudo). As pastas `src`, `docs` e `exemplos` citadas abaixo estão dentro dele.

# Cabe no Bolso — planejador de despesas compartilhadas

Aplicação Java Swing (arquitetura MVC) para planejar um passeio em grupo: cadastra participantes com orçamento, registra despesas **fixas** (divididas entre os selecionados) e **por pessoa** (valor unitário para cada selecionado), calcula quanto cada um vai gastar e indica quem está dentro ou acima do limite. O planejamento é salvo e recuperado por serialização. Inclui o **simulador de alternativas** (objetivo extra).

Atividade final de Programação Orientada a Objetos (N685).

## Requisitos

| Item | Versão |
|---|---|
| JDK | 17 ou superior (testado com OpenJDK 21; o código é compilado com `--release 17`) |
| Dependências externas | nenhuma (somente a biblioteca padrão do Java) |
| Graphviz (opcional) | apenas para regenerar o diagrama UML a partir do `.dot` |

## Organização das pastas

```
cabe-no-bolso/
├── src/main/java/cabenobolso/
│   ├── Main.java                 ponto de entrada (monta modelo, controlador e visão)
│   ├── model/                    MODELO: regras de negócio e cálculos
│   │   ├── Planejamento.java     raiz: participantes, despesas, totais e validações
│   │   ├── Participante.java
│   │   ├── Despesa.java          classe abstrata (calcularRateio polimórfico)
│   │   ├── DespesaFixa.java      divide o valor e distribui os centavos por código
│   │   ├── DespesaPorPessoa.java cobra o valor unitário de cada selecionado
│   │   ├── TipoDespesa.java      enum-fábrica dos tipos
│   │   ├── ResumoParticipante.java
│   │   ├── Dinheiro.java         conversão texto <-> centavos (long)
│   │   └── ValidacaoException.java
│   ├── controller/               CONTROLADOR: recebe as ações da visão
│   │   ├── PlanejamentoController.java
│   │   └── Exemplos.java         caso de referência e cenário da equipe
│   ├── persistence/              PERSISTÊNCIA (contrato + implementação)
│   │   ├── RepositorioPlanejamento.java   interface salvar/carregar
│   │   ├── RepositorioArquivo.java        serialização de objetos
│   │   └── PersistenciaException.java
│   ├── simulacao/                OBJETIVO EXTRA
│   │   ├── SimuladorAlternativas.java
│   │   └── ResultadoSimulacao.java
│   └── view/                     VISÃO: telas Swing
│       ├── JanelaPrincipal.java, PainelParticipantes.java, PainelDespesas.java,
│       ├── PainelResumo.java, PainelSimulador.java, Estilo.java
├── src/test/java/cabenobolso/
│   ├── TestesCabeNoBolso.java    testes automatizados (90 verificações)
│   └── view/CapturasTela.java    gera as capturas de tela do relatório
├── exemplos/
│   ├── passeio-da-turma.cnb      caso de referência da seção 4 (pronto para abrir)
│   └── guaramiranga.cnb          cenário próprio da equipe
├── docs/
│   ├── uml/diagrama-classes.(png|svg|dot)
│   ├── capturas/                 evidências da interface
│   └── resultados-testes.txt     saída da última execução dos testes
├── compilar.sh / compilar.bat
├── executar.sh / executar.bat
└── testar.sh / testar.bat
```

## Compilação e execução

Linux/macOS:

```bash
./compilar.sh          # compila para a pasta out/
./executar.sh          # abre a interface
./executar.sh exemplos/passeio-da-turma.cnb   # abre já com o caso de referência
```

Windows:

```bat
compilar.bat
executar.bat
executar.bat exemplos\passeio-da-turma.cnb
```

Sem os scripts (qualquer sistema):

```bash
javac --release 17 -encoding UTF-8 -d out src/main/java/cabenobolso/*.java src/main/java/cabenobolso/*/*.java
java -cp out cabenobolso.Main
```

## Como usar

1. **Participantes**: informe código (inteiro positivo, único), nome e orçamento → *Cadastrar*. Clique em uma linha para alterar nome/orçamento (*Salvar alterações*) ou *Excluir* (bloqueado se houver despesa vinculada).
2. **Despesas**: descrição, valor, tipo e participantes envolvidos → *Incluir*. Clique em uma linha para editar ou excluir. Marque *Opcional* e defina a prioridade para usar o simulador.
3. **Resumo**: matriz participante × despesa, total individual, orçamento, situação (dentro / excede em R$ X) e custo total. Tudo é recalculado a cada alteração.
4. **Simulador (extra)**: *Simular alternativas* mostra despesas mantidas e retiradas e os totais antes/depois, sem alterar o planejamento.
5. **Arquivo** → *Salvar*, *Salvar como*, *Abrir*, *Novo planejamento*. Mesmo com alguém acima do orçamento, o planejamento pode ser salvo para revisão (a aplicação avisa).
6. **Exemplos** → carrega o caso de referência ou o cenário da equipe sem precisar digitar.

Valores aceitam `90`, `90,00`, `1.234,56` ou `90.5`; no máximo duas casas decimais.

## Como reproduzir os testes

```bash
./testar.sh            # Linux/macOS
testar.bat             # Windows
```

Equivalente manual:

```bash
javac --release 17 -encoding UTF-8 -d out src/main/java/cabenobolso/*.java src/main/java/cabenobolso/*/*.java
javac --release 17 -encoding UTF-8 -cp out -d out-test src/test/java/cabenobolso/TestesCabeNoBolso.java
java -cp out:out-test cabenobolso.TestesCabeNoBolso docs/resultados-testes.txt     # no Windows use ; no lugar de :
```

O programa imprime uma tabela *teste | verificação | esperado | obtido | OK* e encerra com código 0 se todas as verificações passarem. Cobertura:

| Teste | O que verifica |
|---|---|
| T1 | Caso de referência: valor de cada pessoa em cada despesa, totais (75 / 60 / 75), custo R$ 210,00 e situações |
| T2 | Centavos: R$ 100,00 fixa para códigos 1, 2, 3 → 33,34 / 33,33 / 33,33 (mesmo informando fora de ordem) |
| T3 | 16 entradas inválidas recusadas (sem participantes, valor negativo/zero/vazio, código duplicado...) sem alterar o estado |
| T4 | Orçamento de Ana R$ 80,00 → custo continua R$ 75,00, agora dentro do limite |
| T5 | Excluir a atividade recreativa → R$ 60,00 por pessoa e R$ 180,00 no total |
| T6 | Salvar e reiniciar: dados, vínculos (mesmos objetos) e resultados recuperados sem duplicar |
| T7 | Arquivo ausente, corrompido, de texto ou de outro tipo → mensagem; planejamento em uso preservado; início vazio |
| T8–T10 | Edição de despesa (inclusive troca de tipo), exclusão de participante, conversão de valores |
| E1–E4 | Simulador: caso de referência, caso sem solução, cenário da equipe (conferido por força bruta independente), limite de 10 opcionais |

### Roteiro manual (pela interface)

1. `./executar.sh` → *Exemplos* → *Caso de referência*. Aba **Resumo**: Ana 75,00 (excede R$ 5,00), Bruno 60,00 (dentro), Carla 75,00 (excede R$ 5,00), custo R$ 210,00.
2. **Participantes** → selecione Ana → orçamento 80 → *Salvar alterações*. Resumo: Ana dentro do orçamento.
3. **Despesas** → selecione *Atividade recreativa* → *Excluir*. Resumo: 60,00 para cada um, R$ 180,00.
4. **Despesas** → *Incluir* sem marcar participantes → mensagem "Selecione pelo menos um participante" e nada muda.
5. *Arquivo* → *Salvar como* `teste.cnb`, feche a aplicação, abra de novo com `./executar.sh teste.cnb`: tudo volta igual.
6. *Arquivo* → *Abrir* um arquivo qualquer que não seja `.cnb` válido → mensagem de erro; o planejamento aberto continua.

As capturas em `docs/capturas/` podem ser regeneradas com:

```bash
javac --release 17 -encoding UTF-8 -cp out -d out-test src/test/java/cabenobolso/TestesCabeNoBolso.java src/test/java/cabenobolso/view/CapturasTela.java
java -cp out:out-test cabenobolso.view.CapturasTela docs/capturas
```

## Regras de cálculo implementadas

- Valores guardados em **centavos (`long`)**; nenhum `double` participa dos cálculos.
- **Despesa fixa**: `base = valor / n`, `resto = valor % n`; os `resto` primeiros participantes em ordem crescente de código recebem 1 centavo a mais. A soma das partes é sempre igual ao valor.
- **Despesa por pessoa**: cada selecionado paga o valor informado; custo total = valor × quantidade.
- Quem não participa da despesa contribui com zero.
- Total igual ao orçamento = **dentro**; acima, mostra o valor excedido.
- Totais nunca ficam armazenados: são recalculados a cada consulta, então editar/excluir despesas ou alterar orçamentos atualiza tudo.

## Simulador de alternativas (objetivo extra)

Busca exaustiva por máscara de bits sobre as despesas opcionais (até 10 → no máximo 1.024 combinações). Mantém sempre as essenciais; descarta combinações que ultrapassem qualquer orçamento; escolhe a maior soma de prioridades (empate: menor custo). Se as essenciais já não cabem, informa o excesso de cada pessoa e que não há solução. O planejamento original não é alterado.

Caso de referência (transporte e almoço essenciais; atividade prioridade 3; sobremesa prioridade 1): retira a sobremesa → Ana e Carla R$ 65,00, Bruno R$ 50,00, total R$ 180,00. Com orçamento de Ana em R$ 40,00: sem solução (essenciais de Ana = R$ 50,00).

## Diagrama UML

`docs/uml/diagrama-classes.png` (fonte em `diagrama-classes.dot`). Para regenerar:

```bash
dot -Tpng -Gdpi=170 docs/uml/diagrama-classes.dot -o docs/uml/diagrama-classes.png
```
