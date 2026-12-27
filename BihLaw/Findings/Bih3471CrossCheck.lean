import BihLaw.Defeasible

/-!
# BIH-3471, blind cross-check (MH-2570)

Second formalization, from the claim and the corpus text only.

The election law bars a person accused of serious violations of humanitarian law only if they disobey an order to appear: before the Hague Tribunal (čl.
1.6 st. 1), a court in Bosnia and Herzegovina (čl. 1.7) or a foreign court (čl. 1.7a); and whoever was convicted of genocide, crimes against humanity or
war crimes (čl. 1.7b). The Constitution of the canton bars everyone 'optužena od strane suda, za teško kršenje međunarodnog humanitarnog prava' (čl. 91).
It does not say which court. 'Suda' may mean any court or, as in the text of the Constitution of the Federation it follows (čl. IX.4 st. 3), the
Tribunal only; the collision is therefore proved for each court (`collides_for_every_court`), and the witness is a person the Tribunal accused, whom
both readings cover.
-/

namespace BihLaw.Findings.Bih3471CrossCheck

/-- The court that accused or convicted the person. -/
inductive Court where
  /-- the International Tribunal for the former Yugoslavia -/
  | tribunal
  /-- a court of BiH, of an entity or of Brčko District (čl. 1.7) -/
  | domestic
  /-- a court of another country (čl. 1.7a) -/
  | foreign
  deriving DecidableEq, Repr

/-- A person who wants to stand at elections, and the office. -/
structure Situation where
  /-- the office is elected or public and lies in the canton -/
  officeInCanton : Bool
  /-- it is filled at elections under the election law -/
  electedOffice : Bool
  /-- it is the office of deputy in the cantonal Assembly -/
  cantonalDeputy : Bool
  citizen : Bool
  age : Nat
  /-- entered in the Central Voters' Register (čl. 1.4 st. 2, 4.2 t. 1), so a 'birač' (čl. 1.1a t. 19) -/
  registered : Bool
  /-- stands in one constituency and on one list only (čl. 4.2 t. 2) -/
  oneCandidacy : Bool
  /-- holds no office of čl. 1.8 st. 1, or has settled that status (čl. 4.2 t. 3) -/
  statusSettled : Bool
  /-- the court under whose indictment the person is -/
  accusedBy : Option Court
  /-- did not comply with that court's order to appear -/
  disobeysOrder : Bool
  /-- the court that convicted the person -/
  convictedBy : Option Court
  /-- the conviction is for genocide, crimes against humanity or war crimes -/
  convictedOfWarCrime : Bool
  /-- is serving the sentence of that court -/
  serving : Bool
  /-- the act the person is accused or was convicted of is a grave breach of international humanitarian law, as the indictment or judgment has it -/
  graveBreach : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | stands
  | doesNotStand
  deriving DecidableEq, Repr

def AccusedBy (c : Court) (s : Situation) : Prop := s.accusedBy = some c

/-- Accused by some court. -/
def Accused (s : Situation) : Prop := s.accusedBy ≠ none

/-- The election law of BiH, at the article given. -/
def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- The Constitution of the Federation, at the article given. -/
def ustavFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- The Constitution of the canton, at the article given. -/
def ustavKantona (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .constitution, act := "Ustav Tuzlanskog kantona"
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04"
    article }

/-- A bar of čl. 1.6 st. 1, 1.7 or 1.7a, by the court: the person serves its sentence, or is under its indictment and 'nije se povinovala naredbi
da se pojavi'. Čl. 1.7 and 1.7a also ask that the matter be serious violations of humanitarian law and that the Tribunal had reviewed the file; both
are left out, which makes the bars wider and the permission narrower than the law may have it. -/
def BarredBy (c : Court) (s : Situation) : Prop :=
  (s.serving = true ∧ s.convictedBy = some c) ∨ (AccusedBy c s ∧ s.disobeysOrder = true)

/-- The bars of the election law, each with its article. -/
def electionLawBars : List (Exception Situation) :=
  [{ source := izborni "čl. 1.6 st. 1", holds := BarredBy .tribunal },
   { source := izborni "čl. 1.7", holds := BarredBy .domestic },
   { source := izborni "čl. 1.7a", holds := BarredBy .foreign },
   { source := izborni "čl. 1.7b", holds := fun s => s.convictedBy ≠ none ∧ s.convictedOfWarCrime = true }]

/-- Čl. 1.4 st. 1: 'Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo da glasa i da bude biran …, u skladu s
odredbama ovog zakona', with the entry in the register (st. 2) and the conditions of čl. 4.2 for a candidate 'za sve organe na svim nivoima vlasti'. The
right is bounded by 'ovog zakona', so by the bars of this law and not by those of another act. That is an inference; the other reading is the
control `no_conflict_if_cantons_may_add`. The exclusions of čl. 20.9a ended on 31 December 2007. -/
def rightToStand : Norm Situation Conduct where
  source := izborni "čl. 1.4 st. 1; čl. 1.6 st. 1; čl. 1.7; čl. 1.7a; čl. 1.7b"
  scope s := s.electedOffice = true ∧ s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.oneCandidacy = true ∧ s.statusSettled = true
  exceptions := electionLawBars
  deontic := .permission fun _ c => c = .stands

/-- Constitution of the Federation čl. V.5 st. 5: 'Svaki birač može biti biran za kantonalnog poslanika.' Who is a voter the election law says (čl. 1.1a
t. 19), and its bars apply. The Constitution has its own bar, čl. IX.4 st. 3: whoever serves a sentence of the Tribunal, or is accused by it and
'ne pojavi pred Sudom po njegovom pozivu'. Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom', so it
outranks the cantonal constitution; that makes the cantonal rule unlawful where they collide and reconciles nothing. -/
def everyVoterMayBeDeputy : Norm Situation Conduct where
  source := ustavFBiH "čl. V.5 st. 5"
  scope s := s.cantonalDeputy = true ∧ s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true
  exceptions := { source := ustavFBiH "čl. IX.4 st. 3", holds := BarredBy .tribunal } :: electionLawBars
  outranks := fun src => src.jurisdiction = .canton "Tuzlanski"
  deontic := .permission fun _ c => c = .stands

/-- Čl. 91: 'Nijedna osoba koja izdržava kaznu izrečenu od strane suda, za teško kršenje međunarodnog humanitarnog prava, i nijedna osoba koja je
optužena od strane suda, za teško kršenje međunarodnog humanitarnog prava, ne može se kandidovati ili vršiti bilo koju izbornu ili drugu javnu
funkciju.' Two groups; neither has a condition that the person disobeys the court. The canton can speak only of offices in the canton. The article stands
among the transitional provisions but sets no end. -/
def cantonalBar : Norm Situation Conduct where
  source := ustavKantona "čl. 91"
  scope s := s.officeInCanton = true ∧ s.graveBreach = true ∧ (Accused s ∨ s.serving = true)
  deontic := .duty fun _ c => c = .doesNotStand

/-- Čl. 91 with 'suda' read as the Tribunal alone. -/
def cantonalBarTribunalOnly : Norm Situation Conduct :=
  { cantonalBar with
    scope := fun s => s.officeInCanton = true ∧ s.graveBreach = true ∧
      (AccusedBy .tribunal s ∨ (s.serving = true ∧ s.convictedBy = some .tribunal)) }

/-- In the gap between the two rules: accused, obeys, convicted of nothing. -/
def ObedientAccused (s : Situation) : Prop :=
  s.officeInCanton = true ∧ s.graveBreach = true ∧ Accused s ∧ s.disobeysOrder = false ∧ s.convictedBy = none

theorem not_barred {s : Situation} (hd : s.disobeysOrder = false) (hc : s.convictedBy = none) :
    ∀ e ∈ electionLawBars, ¬ e.holds s := by
  intro e he
  simp only [electionLawBars, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [BarredBy, hd, hc]

theorem unsettled : ¬ Settled rightToStand cantonalBar ∧ ¬ Settled cantonalBar rightToStand :=
  unsettled_of_order_ne (by simp [rightToStand, cantonalBar, izborni, ustavKantona]) (fun h => h) (fun h => h)

theorem unsettled_federal :
    ¬ Settled everyVoterMayBeDeputy cantonalBar ∧ ¬ Settled cantonalBar everyVoterMayBeDeputy :=
  unsettled_of_order_ne (by simp [everyVoterMayBeDeputy, cantonalBar, ustavFBiH, ustavKantona]) (fun h => h) (fun h => h)

/-- Every person in the gap who otherwise meets the election law's conditions is allowed to stand by it and forbidden by the canton. -/
theorem collides_for_every_court (s : Situation) (hs : rightToStand.scope s) (hg : ObedientAccused s) :
    GenuineConflictAt rightToStand cantonalBar s := by
  obtain ⟨ho, hb, ha, hd, hc⟩ := hg
  exact ⟨⟨⟨hs, not_barred hd hc⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hb, Or.inl ha⟩, .stands, rfl, fun h => by cases h⟩, unsettled⟩

/-- A registered citizen aged fifty stands for the Assembly of the canton. The Tribunal has accused them of a war crime; they came to The
Hague when summoned and the case is not decided. -/
def witness : Situation :=
  { officeInCanton := true, electedOffice := true, cantonalDeputy := true, citizen := true, age := 50, registered := true
    oneCandidacy := true, statusSettled := true, accusedBy := some .tribunal, disobeysOrder := false, convictedBy := none
    convictedOfWarCrime := false, serving := false, graveBreach := true }

/-- **BIH-3471.** `witness` meets čl. 1.4 st. 1 and 4.2 of the election law and none of its bars: they obeyed the order (čl. 1.6 st. 1) and
nobody convicted them (čl. 1.7b). So they may stand. By čl. 91 of the cantonal constitution the accusation alone forbids it. A state law and a
cantonal constitution belong to different legal orders; no rule reconciles them. -/
theorem conflict : GenuineConflict rightToStand cantonalBar :=
  ⟨witness, collides_for_every_court witness (by simp [rightToStand, witness]) (by simp [ObedientAccused, Accused, witness])⟩

/-- The same person, against the federal Constitution: a voter, not reached by its own bar (čl. IX.4 st. 3). -/
theorem conflict_federal_constitution : GenuineConflict everyVoterMayBeDeputy cantonalBar := by
  refine ⟨witness, ⟨⟨by simp [everyVoterMayBeDeputy, witness], ?_⟩,
    Norm.applies_of_no_exceptions rfl (by simp [cantonalBar, AccusedBy, Accused, witness]), .stands, rfl, fun h => by cases h⟩, unsettled_federal⟩
  intro e he
  rcases List.mem_cons.mp he with rfl | he
  · simp [BarredBy, witness]
  · exact not_barred (s := witness) rfl rfl e he

/-- The same witness with 'suda' read as the Tribunal alone. -/
theorem conflict_tribunal_only : GenuineConflict rightToStand cantonalBarTribunalOnly :=
  ⟨witness, ⟨⟨by simp [rightToStand, witness], not_barred rfl rfl⟩,
    Norm.applies_of_no_exceptions rfl (by simp [cantonalBarTribunalOnly, cantonalBar, AccusedBy, witness]), .stands, rfl, fun h => by cases h⟩,
    unsettled_of_order_ne (by simp [rightToStand, cantonalBarTribunalOnly, cantonalBar, izborni, ustavKantona]) (fun h => h) (fun h => h)⟩

/-- Control: an accused person who disobeys the Tribunal is barred by both, so nothing collides. -/
theorem no_conflict_if_disobeys (s : Situation) (ha : AccusedBy .tribunal s) (hd : s.disobeysOrder = true) :
    ¬ GenuineConflictAt rightToStand cantonalBar s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, Or.inr ⟨ha, hd⟩⟩)

/-- Control: so is whoever was convicted of a war crime, for ever. -/
theorem no_conflict_if_war_criminal (s : Situation) (hc : s.convictedBy ≠ none) (hw : s.convictedOfWarCrime = true) :
    ¬ GenuineConflictAt rightToStand cantonalBar s :=
  not_genuine_of_defeated (Or.inl ⟨{ source := izborni "čl. 1.7b", holds := fun s => s.convictedBy ≠ none ∧ s.convictedOfWarCrime = true },
    by simp [rightToStand, electionLawBars], hc, hw⟩)

/-- The right to stand read as open to further bars of the cantons. -/
def rightOpenToCantonalBars : Norm Situation Conduct :=
  { rightToStand with exceptions := { source := cantonalBar.source, holds := cantonalBar.scope } :: electionLawBars }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_cantons_may_add : ¬ GenuineConflict rightOpenToCantonalBars cantonalBar := fun ⟨_, h⟩ =>
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih3471CrossCheck
