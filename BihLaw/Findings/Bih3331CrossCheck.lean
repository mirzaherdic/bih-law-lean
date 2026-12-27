import BihLaw.Defeasible

/-!
# BIH-3331 (cross-check, MH-2496)

The police must ban a peaceful gathering in Tuzlanski canton notified late (čl. 17 tač. d); Convention čl. 11 and Covenant čl. 21 allow
only limits necessary in a democratic society.

Second formalization, written from the claim and the corpus text before the first module was opened. The method's module
`docs/method/conflicts.md` ("A fixed ban against a treaty freedom with limits") was read first, as the issue type
requires; it names these findings and says how their class is modelled, so the choice of model is not independent of it.
-/

namespace BihLaw.Findings.Bih3331CrossCheck

/-- A gathering and its notice. -/
structure Gathering where
  /-- It serves the peaceful expression of convictions or interests, without violence. -/
  peaceful : Bool
  /-- A protest of one person. -/
  individual : Bool
  /-- An organiser prepares and calls it (not a spontaneous gathering). -/
  organised : Bool
  /-- The law asks for no notice: meetings in closed premises
  (čl. 12 st. 1), gatherings under the election law (čl. 12 st. 2), spontaneous ones in the space of čl. 15 (čl. 8 st. 3). -/
  exempt : Bool
  /-- Whole hours from the filing of the notice to the announced start. -/
  hoursBefore : Nat
  /-- The notice has all the data and documents the law asks for. -/
  complete : Bool
  /-- The notice explains why it was not filed in the ordinary time. -/
  explained : Bool
  /-- The notice was not completed in 24 hours and counts as not filed (čl. 11a st. 2). -/
  deemedUnfiled : Bool
  /-- Its participants are members of the armed forces, the police or the state administration. -/
  serviceMembers : Bool
  /-- It is a political activity of foreigners. -/
  foreigners : Bool
  /-- A derogation in a public emergency is in force (Convention čl. 15, Covenant čl. 4). -/
  derogation : Bool
  /-- It aims at destroying the rights of others (Convention čl. 17, Covenant čl. 5). -/
  abuse : Bool

/-- What the police do about the notified gathering. -/
structure Conduct where
  /-- They ban it. -/
  ban : Bool
  /-- They order additional security measures instead or as well. -/
  measures : Bool

def lawSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15"
    article := "čl. 17 tač. d" }

/-- čl. 10 st. 5: 'Izuzetno od stavka (4) ovog članka, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48
sati prije početka održavanja mirnog okupljanja, uz obrazloženje neprijavljivanja u propisanom roku.' -/
def specialReasons : OpenTerm Gathering :=
  { term := "naročito opravdanih razloga"
    source := { lawSource with article := "čl. 10 st. 5" }
    decidedBy := "the police station or the Police Directorate, on appeal the Ministry of the Interior"
    why := "The law does not say which reasons are particularly justified." }

/-- Filed in time. Čl. 10 st. 4: 'najkasnije sedam dana prije početka održavanja
mirnog okupljanja' (7 days are 168 hours); čl. 10 st. 5 lets it be filed later, up to 48 hours
before the start, for particularly justified reasons **and** with an explanation. -/
def InTime (s : Gathering) : Prop :=
  168 ≤ s.hoursBefore ∨ (48 ≤ s.hoursBefore ∧ s.explained = true ∧ specialReasons.Holds s)

/-- Čl. 17: 'Zabranit će se održavanje mirnog okupljanja, ako: … d) nije blagovremeno i uredno prijavljeno kada je
prijavljivanje obvezno'.
Conditions encoded: an organised peaceful gathering (čl. 8 st. 1; not a protest of one person), for which notice is
due (not `exempt`), and a notice that is not both in time and complete. Čl. 18 st. 2 wants the ban
issued 'najkasnije 48 sati prije prijavljenog početka'; a later notice leaves no time for it, so 48 hours are a
condition here (the narrower reading).
Čl. 11a st. 3 treats a notice that counts as not filed 'kao mirno okupljanje bez prijave iz člana 15.': an exception. -/
def order : Norm Gathering Conduct :=
  { source := lawSource
    enacted := 20120225
    scope := fun s => s.peaceful = true ∧ s.organised = true ∧ s.individual = false ∧ s.exempt = false ∧
      48 ≤ s.hoursBefore ∧ ¬ (InTime s ∧ s.complete = true)
    exceptions := [ { source := { lawSource with article := "čl. 11a st. 3" }, holds := fun s => s.deemedUnfiled = true } ]
    deontic := .duty fun _ c => c.ban = true }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99; text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article := "čl. 11 st. 1, 2" }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71; text read: UN Mission in Kosovo, Bosnian translation"
    article := "čl. 21" }

/-- Convention čl. 11 st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u
demokratskom društvu u interesu nacionalne sigurnosti ili javne sigurnosti, u cilju sprječavanja nereda ili zločina,
zaštite zdravlja ili morala ili zaštite prava sloboda drugih.' The corpus text has the typo 'neohodan'. The term is
taken whole, with its aims: it holds in `s` when the ban of the gathering, on the ground of the notice alone, passes the test. -/
def necessaryConvention : OpenTerm Gathering :=
  { term := "neohodan u demokratskom društvu"
    source := conventionSource
    decidedBy := "the police station or the Police Directorate, then the courts; last the Constitutional Court of BiH and the European Court of Human Rights"
    why := "It weighs the aim of the restriction against the freedom in the single case; the text gives no measure." }

/-- Covenant čl. 21: 'ograničenja nametnutih u skladu sa zakonom, a koja su potrebna u jednom demokratskom društvu u
interesu nacionalne sigurnosti, javne sigurnosti, javnog reda ili radi zaštite javnog zdravlja ili morala ili prava i
sloboda drugih lica.' -/
def necessaryCovenant : OpenTerm Gathering :=
  { term := "potrebna u jednom demokratskom društvu"
    source := covenantSource
    decidedBy := "the police station or the Police Directorate, then the courts; last the Constitutional Court of BiH"
    why := "It weighs the aim of the restriction against the freedom in the single case; the text gives no measure." }

/-- Exceptions of the Convention's freedom. The restriction is always 'propisan zakonom' here (the cantonal law
prescribes it), so the first one is the necessity test alone. The others: čl. 11 st. 2, second sentence ('zakonitih
ograničenja na ona prava koja uživaju pripadnici oružanih snaga, policije ili državne administracije'), čl. 15
(derogation), čl. 16 ('ograničavaju političku djelatnost stranaca') and čl. 17 (abuse of rights). -/
def conventionExceptions : List (Exception Gathering) :=
  [ { source := conventionSource, holds := fun s => necessaryConvention.Holds s },
    { source := conventionSource, holds := fun s => s.serviceMembers = true },
    { source := { conventionSource with article := "čl. 15 st. 1" }, holds := fun s => s.derogation = true },
    { source := { conventionSource with article := "čl. 16" }, holds := fun s => s.foreigners = true },
    { source := { conventionSource with article := "čl. 17" }, holds := fun s => s.abuse = true } ]

/-- Exceptions of the Covenant's freedom: the necessity test of čl. 21, čl. 4 (derogation), čl. 5 st. 1 (abuse). -/
def covenantExceptions : List (Exception Gathering) :=
  [ { source := covenantSource, holds := fun s => necessaryCovenant.Holds s },
    { source := { covenantSource with article := "čl. 4 st. 1" }, holds := fun s => s.derogation = true },
    { source := { covenantSource with article := "čl. 5 st. 1" }, holds := fun s => s.abuse = true } ]

/-- Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja … s drugima'. Condition: a peaceful
gathering of more than one person. Ustav BiH čl. II st. 2 applies it directly and gives it 'prioritet nad svim ostalim
zakonima' (`outranks`, every law); čl. II st. 6 binds 'organi vlasti … koji djeluju unutar entiteta', so the police
too. What it asks of them: not to ban such a gathering unless an exception holds. Lesser measures are not judged. -/
def freedomConvention : Norm Gathering Conduct :=
  { source := conventionSource
    scope := fun s => s.peaceful = true ∧ s.individual = false
    exceptions := conventionExceptions
    outranks := fun src => src.rank = .law
    deontic := .duty fun _ c => c.ban = false }

/-- Covenant čl. 21: 'Priznaje se pravo mirnog okupljanja.' Same conditions. Ustav BiH Aneks I lists the Covenant
among the agreements that apply in BiH. No clause read ranks it above a cantonal law in so many words, so `outranks` is left
empty; the result does not depend on it. -/
def freedomCovenant : Norm Gathering Conduct :=
  { source := covenantSource
    scope := fun s => s.peaceful = true ∧ s.individual = false
    exceptions := covenantExceptions
    deontic := .duty fun _ c => c.ban = false }

/-- The witness: an organised peaceful protest on a suitable square, notice complete, filed 96 hours before the start
with no explanation. No other ground for a ban is met: no danger to people, property, traffic, health or order. -/
def witness : Gathering :=
  { peaceful := true, individual := false, organised := true, exempt := false, hoursBefore := 96
    complete := true, explained := false
    deemedUnfiled := false
    serviceMembers := false, foreigners := false, derogation := false, abuse := false }

/-- The canton's rule governs the witness. -/
theorem order_applies : order.applies witness := by
  constructor
  · simp [order, InTime, witness]
  · intro e he
    simp [order] at he
    subst he
    simp [witness]

theorem convention_applies (h : ¬ necessaryConvention.Holds witness) : freedomConvention.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freedomConvention, conventionExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact h
  all_goals simp [witness]

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : freedomCovenant.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freedomCovenant, covenantExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h
  all_goals simp [witness]

/-- An organised peaceful protest is notified 96 hours before its start, complete but with no explanation for the delay, and
endangers nobody. It is late for the ordinary time (168 hours) and cannot use the later one without an explanation, so
čl. 17 tač. d orders the ban. It is a peaceful gathering of several people, so Convention čl. 11 protects it.
**If** the competent body finds that the ban of the gathering for that reason alone is not 'neohodan u demokratskom društvu', the
cantonal law orders what the Convention forbids. The norms are of different legal orders and neither yields, so nothing
reconciles them. -/
theorem conflict (h : ¬ necessaryConvention.Holds witness) : GenuineConflict order freedomConvention := by
  refine ⟨witness, ⟨order_applies, convention_applies h, ?_⟩, ?_⟩
  · intro c hc
    have h1 : c.ban = true := hc.1
    have h2 : c.ban = false := hc.2
    simp [h1] at h2
  · exact unsettled_of_order_ne (by simp [order, lawSource, freedomConvention, conventionSource]) id id

/-- The same gathering and the Covenant, under the same kind of hypothesis. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict order freedomCovenant := by
  refine ⟨witness, ⟨order_applies, covenant_applies h, ?_⟩, ?_⟩
  · intro c hc
    have h1 : c.ban = true := hc.1
    have h2 : c.ban = false := hc.2
    simp [h1] at h2
  · exact unsettled_of_order_ne (by simp [order, lawSource, freedomCovenant, covenantSource]) id id

/-- Which norm to apply: the Convention (Ustav BiH čl. II st. 2). It does not settle the conflict. -/
theorem convention_prevails (h : ¬ necessaryConvention.Holds witness) : Prevails freedomConvention order witness := by
  refine ⟨convention_applies h, order_applies, ⟨.superior, Or.inr (Or.inr rfl), id⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, order, lawSource, freedomConvention, conventionSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, order, lawSource, freedomConvention, conventionSource])
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, order, lawSource, freedomConvention, conventionSource])
    · exact absurd h.1 (by simp [order, lawSource])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: in every situation where the test is met, nothing collides with the Convention. -/
theorem no_collision_if_necessary (s : Gathering) (h : necessaryConvention.Holds s) :
    ¬ Collide order freedomConvention s :=
  not_collide_of_defeated_right ⟨_, (List.mem_cons_self _ _), h⟩

/-- Control: the same for the Covenant. -/
theorem no_collision_if_necessary_covenant (s : Gathering) (h : necessaryCovenant.Holds s) :
    ¬ Collide order freedomCovenant s :=
  not_collide_of_defeated_right ⟨_, (List.mem_cons_self _ _), h⟩

/-- Control, a reading not taken: a clear general line on notice is a permitted limit by itself, with no look at the
case. -/
def freedomIfClearLineEnough : Norm Gathering Conduct :=
  { freedomConvention with
    exceptions := { source := conventionSource, holds := order.scope } :: conventionExceptions }

/-- On that reading nothing collides anywhere. -/
theorem no_collision_if_clear_line_enough (s : Gathering) : ¬ Collide order freedomIfClearLineEnough s := by
  intro hc
  exact hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1

/-- Control, a reading not taken: čl. 5 st. 1 ('Samo ovim zakonom mogu se propisati
ograničenja slobode javnog okupljanja koja su nužna u demokratskom društvu …') is read as a condition of every ban, so that the police test necessity in each
case. The clause describes what the law prescribes and speaks of the law, while the ban's own article says
'Zabranit će se' with no test; hence it is not in `order`. -/
def orderIfLawTests : Norm Gathering Conduct :=
  { order with
    exceptions := { source := { lawSource with article := "čl. 5 st. 1" },
                    holds := fun s => ¬ necessaryConvention.Holds s } :: order.exceptions }

/-- On that reading nothing collides: where the ban is not necessary, the law orders none. -/
theorem no_collision_if_law_tests (s : Gathering) : ¬ Collide orderIfLawTests freedomConvention s := by
  intro hc
  have h1 : ¬ ¬ necessaryConvention.Holds s := hc.1.2 _ (List.mem_cons_self _ _)
  exact h1 (hc.2.1.2 _ (List.mem_cons_self _ _))

end BihLaw.Findings.Bih3331CrossCheck
