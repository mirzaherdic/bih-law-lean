import BihLaw.Defeasible

/-!
# BIH-3330, second formalization (MH-2730)

Peaceful assembly at night in Tuzlanski kanton: the cantonal Zakon o javnom okupljanju, čl. 13a, lets it be held
only between 8.00 and 22.00; the European Convention, čl. 11, gives everyone the freedom of peaceful assembly and
allows only limits that are necessary in a democratic society. Written from the articles alone, before the first
module was opened.
-/

namespace BihLaw.Findings.Bih3330CrossCheck

/-- A planned gathering and the person who wants to hold it. -/
structure Situation where
  /-- 'na području Tuzlanskog kantona' (čl. 1 st. 1) -/
  inTuzlanskiKanton : Bool
  /-- A gathering of people, 'javnog nenasilnog' (čl. 8 st. 1), 'mirnog okupljanja' (Convention čl. 11 st. 1). -/
  peaceful : Bool
  /-- 'radi javnog … izražavanja političkih, socijalnih i drugih uvjerenja i interesa' (čl. 8 st. 1, 2) -/
  expressesConvictions : Bool
  /-- 'svako organizirano okupljanje građana' (čl. 8 st. 1) -/
  organised : Bool
  /-- 'neorganizirano, spontano okupljanje … u posebnim, iznenadnim i po društvenu zajednicu relevantnim
  situacijama' at the place of čl. 15 (čl. 8 st. 2) -/
  spontaneousUnderPar2 : Bool
  /-- Held by a party, coalition, list or independent candidate under the election law (čl. 12 st. 2). -/
  electoral : Bool
  /-- The place is suitable (čl. 3, 13) and none of those of čl. 14. -/
  lawfulPlace : Bool
  /-- Reported in time and in full, for the hours planned (čl. 10, 11). -/
  dulyReported : Bool
  /-- One of the 'pripadnici oružanih snaga, policije ili državne administracije' (Convention čl. 11 st. 2). -/
  forcesPoliceAdministration : Bool
  /-- Political activity of a foreigner (Convention čl. 16). -/
  foreignersPoliticalActivity : Bool
  /-- A derogation in war or public emergency covers the case (Convention čl. 15). -/
  derogation : Bool
  /-- Aimed at destroying the rights of others (Convention čl. 17). -/
  abuseOfRights : Bool

/-- What is done: the gathering is not held, or held from one time to another, in minutes counted from midnight
at the beginning of the day it starts (an end after 1440 is on a later day). -/
inductive Conduct where
  | notHeld
  | held (start finish : Nat)

/-- 8.00 and 22.00 in minutes. -/
def opens : Nat := 8 * 60
def closes : Nat := 22 * 60

/-- The gathering lies within the hours of čl. 13a, both ends included. -/
def withinHours : Conduct → Prop
  | .notHeld => True
  | .held a b => opens ≤ a ∧ b ≤ closes

def cantonSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article := "čl. 13a" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99", article := "čl. 11 st. 1" }

/-- Čl. 13a: 'Mirno okupljanje se može održati u vremenu od 08,00 do 22,00 sata.' Read as the only hours: an
article that merely allowed those hours would add nothing to čl. 1 st. 2 ('slobodna'), and čl. 38 st. 1 b names
čl. 13a in the item that fines an assembly held 'suprotno prijavi u pogledu … vremena održavanja' (it does not plainly
fine one held as reported; this sentence was made exact after the comparison, the norm is unchanged).

Scope: a peaceful assembly of čl. 8, organised (st. 1) or spontaneous (st. 2), in the canton (čl. 1 st. 1). It has
no condition on place, number, noise or notice. Exception, čl. 12 st. 2: 'Političke stranke, koalicije, liste
neovisnih kandidata i neovisni kandidati organiziraju i održavaju mirna okupljanja sukladno odredbama Izbornog zakona
Bosne i Hercegovine.' In force the day after publication of 11/15 (7. 10. 2015). -/
def hoursRule : Norm Situation Conduct where
  source := cantonSource
  enacted := 20151008
  scope := fun s => s.inTuzlanskiKanton = true ∧ s.peaceful = true ∧ s.expressesConvictions = true ∧
    (s.organised = true ∨ s.spontaneousUnderPar2 = true)
  exceptions := [{ source := { cantonSource with article := "čl. 12 st. 2" }, holds := fun s => s.electoral = true }]
  deontic := .duty fun _ c => withinHours c

/-- Convention čl. 11 st. 2: a limit 'koji je neohodan u demokratskom društvu' for one of the listed aims. Here the
limit is that of čl. 13a, applied to the gathering of the situation. -/
def necessary : OpenTerm Situation where
  term := "neohodan u demokratskom društvu"
  source := { conventionSource with article := "čl. 11 st. 2" }
  decidedBy := "the courts of BiH, the Constitutional Court of BiH and the European Court of Human Rights"
  why := "It weighs the interference against the listed aims in the case at hand; the text gives no measure."

/-- What čl. II st. 2 of the BiH Constitution ranks below the Convention: 'Ovi akti imaju prioritet nad svim ostalim
zakonima.' Here, the laws of the canton. -/
def belowConvention (src : Source) : Prop :=
  src.jurisdiction = .canton "Tuzlanski" ∧ src.rank = .law

/-- Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja …', directly applicable (BiH Constitution
čl. II st. 2, st. 3 i). The freedom is read to include the choice of the hour. Its limits are exceptions: a limit laid
down by law and necessary (st. 2, first sentence; čl. 13a is laid down by law, so necessity is what is left), the forces, the police and
the administration (st. 2, second sentence), foreigners' political activity (čl. 16), derogation (čl. 15) and abuse
(čl. 17). -/
def freedom : Norm Situation Conduct where
  source := conventionSource
  scope := fun s => s.peaceful = true
  exceptions :=
    [ { source := { conventionSource with article := "čl. 11 st. 2" }, holds := necessary.Holds },
      { source := { conventionSource with article := "čl. 11 st. 2" },
        holds := fun s => s.forcesPoliceAdministration = true },
      { source := { conventionSource with article := "čl. 16" },
        holds := fun s => s.foreignersPoliticalActivity = true },
      { source := { conventionSource with article := "čl. 15" }, holds := fun s => s.derogation = true },
      { source := { conventionSource with article := "čl. 17" }, holds := fun s => s.abuseOfRights = true } ]
  outranks := belowConvention
  deontic := .permission fun _ _ => True

/-- A citizen reports in time a silent vigil of a few people, from 22.00 to 23.00, on a suitable square, outside an
election campaign. -/
def witness : Situation where
  inTuzlanskiKanton := true
  peaceful := true
  expressesConvictions := true
  organised := true
  spontaneousUnderPar2 := false
  electoral := false
  lawfulPlace := true
  dulyReported := true
  forcesPoliceAdministration := false
  foreignersPoliticalActivity := false
  derogation := false
  abuseOfRights := false

theorem hoursRule_applies : hoursRule.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [hoursRule, List.mem_singleton] at he
  subst he
  simp [witness]

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact h
  all_goals simp [witness]

/-- **The conflict.** The vigil of `witness`, from 22.00 to 23.00, is a peaceful assembly under čl. 8 st. 1, so čl. 13a
forbids it at that hour, although it is reported and its place is lawful. It is a peaceful assembly under čl. 11 of the
Convention too, which allows it unless the limit is necessary in a democratic society. If the competent court finds that
it is not (`h`), the one allows what the other forbids. The norms are of different legal orders and neither gives way by
its own words, so only the priority of the Convention decides, and that does not cure the cantonal law. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict freedom hoursRule :=
  ⟨witness,
    ⟨freedom_applies h, hoursRule_applies, .held closes (23 * 60), trivial,
      fun hc => absurd hc.2 (by decide)⟩,
    unsettled_of_order_ne (by simp [freedom, hoursRule, conventionSource, cantonSource]) id id⟩

/-- The norm to apply there is the Convention's (BiH Constitution čl. II st. 2). -/
theorem convention_prevails (h : ¬ necessary.Holds witness) : Prevails freedom hoursRule witness := by
  refine ⟨freedom_applies h, hoursRule_applies, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β hp
  have hne : hoursRule.source.jurisdiction ≠ freedom.source.jurisdiction := by
    simp [freedom, hoursRule, conventionSource, cantonSource]
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | express => exact hp.elim id fun x => x.1
  | superior =>
    rcases hp.1 with x | x | x
    · exact hne x.1
    · exact absurd x.1 (by simp [hoursRule, cantonSource])
    · exact x

/-! ## Controls -/

/-- Where the limit is necessary, nothing collides. -/
theorem no_collision_if_necessary {s : Situation} (h : necessary.Holds s) : ¬ Collide freedom hoursRule s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- An election rally under čl. 12 st. 2 is outside čl. 13a. -/
theorem no_collision_if_electoral {s : Situation} (h : s.electoral = true) : ¬ Collide freedom hoursRule s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Reading not taken: čl. 13a only allows the hours it names and forbids no other. Two permissions never collide. -/
def hoursOnlyAllowed : Norm Situation Conduct :=
  { hoursRule with deontic := .permission fun _ c => withinHours c }

theorem no_conflict_if_hours_only_allowed : ¬ GenuineConflict freedom hoursOnlyAllowed :=
  fun ⟨_, h, _⟩ => h.2.2

/-- Reading not taken: čl. 5 st. 1 of the cantonal law ('ograničenja … koja su nužna u demokratskom društvu') takes the
unnecessary cases out of čl. 13a itself. It says what the law may lay down and gives the police no test. -/
def hoursIfNecessary : Norm Situation Conduct :=
  { hoursRule with
    exceptions := { source := { cantonSource with article := "čl. 5 st. 1" }, holds := fun s => ¬ necessary.Holds s }
      :: hoursRule.exceptions }

theorem no_conflict_if_law_limits_itself : ¬ GenuineConflict freedom hoursIfNecessary := by
  intro ⟨s, h, _⟩
  exact h.2.1.2 _ (List.Mem.head _) (h.1.2 _ (List.Mem.head _))

/-- Reading not taken: the freedom leaves the hour to the law, or a clear line on the hours is enough by itself. -/
def freedomWithinHours : Norm Situation Conduct :=
  { freedom with deontic := .permission fun _ c => withinHours c }

theorem no_conflict_if_hour_left_to_law : ¬ GenuineConflict freedomWithinHours hoursRule :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hc => hc.2 hc.1

end BihLaw.Findings.Bih3330CrossCheck
