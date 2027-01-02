import BihLaw.Defeasible

/-!
# BIH-2700, second formalization (MH-3950)

Written from the claim and the articles alone. The care allowance of war invalids in the FBiH has three degrees. The law puts an
invalid of group I who is wholly unable to care for themselves, and needs constant care, into the first degree (čl. 13 st. 2 tač.
1). The Minister's rulebook goes by the kind of damage: group I with one of the fourteen damages of čl. 2 st. 1 is in the first
degree, group I with any other damage of the List of percentages is in the second (čl. 3). Čl. 2 st. 2 lets the first degree be
given for other damages too, but only where the invalid has further damages beside the one of čl. 3.

So an invalid of group I with a single damage outside čl. 2 st. 1, and wholly unable to care for themselves, falls between them. The
List has such damages: point 196 b, 'organski traumatski psihosindrom', severe disorders, '70 do 100% - I grupa', which needs a
direct link with an injury of the brain. The List was read without its changes 17/13 and 34/18, which the corpus does not have; the
theorem needs only some damage of the List outside čl. 2 st. 1 that gives group I, which čl. 3 itself takes for granted.

Whether the person is wholly unable to care for themselves is a fact the medical commission finds (čl. 46, 47), so it is a field and
no open term.
-/

namespace BihLaw.Findings.Bih2700CrossCheck

/-- A damage to the body ('oštećenje organizma'). -/
structure Damage where
  /-- It is in the 'Lista procenata vojnog invaliditeta'. -/
  inList : Bool
  /-- It is one of the damages named in čl. 2 st. 1 of the rulebook. -/
  inArticle2 : Bool
  deriving Repr, DecidableEq

/-- A war invalid whose degree of the care allowance is decided. -/
structure Situation where
  /-- The group of military disability, 1 to 10 (law čl. 10). -/
  group : Nat
  damages : List Damage
  /-- 'potpuno nesposobni da se brinu o sebi i samostalno obavljaju osnovne životne potrebe' -/
  whollyUnable : Bool
  /-- 'kojima je potrebna stalna njega i pomoć drugog lica' -/
  needsConstantCare : Bool
  /-- One of the persons who cannot exercise rights under the law (čl. 36 st. 1). -/
  excluded : Bool
  deriving Repr, DecidableEq

/-- The degree given. -/
inductive Degree where
  | first
  | second
  | third
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida"
    gazette := "Službene novine Federacije BiH 41/04", article := article }

/-- Law čl. 36 st. 1: "Prava, prema ovom Zakonu, ne mogu ostvariti: …" It takes the person out of both rules. -/
def noRights : Exception Situation :=
  { source := law "čl. 36 st. 1", holds := fun s => s.excluded = true }

/-- Law čl. 13 st. 2 tač. 1: "u prvi stepen - ratni vojni invalidi I grupe, koji su potpuno nesposobni da se brinu o sebi i samostalno
obavljaju osnovne životne potrebe, a kojima je potrebna stalna njega i pomoć drugog lica". St. 1 (groups I to IV, unable to meet the
basic needs of life without another's help) adds nothing to these conditions. -/
def firstDegree : Norm Situation Degree :=
  { source := law "čl. 13 st. 2 tač. 1"
    scope := fun s => s.group = 1 ∧ s.whollyUnable = true ∧ s.needsConstantCare = true
    exceptions := [noRights]
    deontic := .duty fun _ d => d = .first }

/-- Rulebook čl. 2 st. 1: group I with one of the named damages is in the first degree. -/
def namedDamage : Exception Situation :=
  { source := rulebook "čl. 2 st. 1", holds := fun s => ∃ d ∈ s.damages, d.inArticle2 = true }

/-- Rulebook čl. 2 st. 2: "Izuzetno … u prvi stepen dodatka … mogu se razvrstati i vojni invalidi I grupe kod kojih, pored oštećenja
organizma iz člana 3. ovog pravilnika postoje i druga oštećenja organizma (…), koja vojnog invalida čine nesposobnim za vršenje svih
osnovnih životnih potreba i zahtijevaju neprekidnu njegu i pomoć od strane drugog lica." Two damages at least. Read widely: that the
damages together make the person unable is enough, and 'mogu' is taken as if it ordered the first degree. -/
def furtherDamages : Exception Situation :=
  { source := rulebook "čl. 2 st. 2"
    holds := fun s => 2 ≤ s.damages.length ∧ s.whollyUnable = true ∧ s.needsConstantCare = true }

/-- Rulebook čl. 3: "U drugi stepen dodatka za njegu i pomoć od strane drugog lica razvrstavaju se vojni invalidi I grupe kod kojih
postoji ma koje oštećenje organizma iz Liste procenata vojnog invaliditeta, koje nije obuhvaćeno članom 2. stav 1. ovog pravilnika." -/
def secondDegree : Norm Situation Degree :=
  { source := rulebook "čl. 3"
    scope := fun s => s.group = 1 ∧ ∃ d ∈ s.damages, d.inList = true ∧ d.inArticle2 = false
    exceptions := [noRights, namedDamage, furtherDamages]
    deontic := .duty fun _ d => d = .second }

/-- A damage of the List that čl. 2 st. 1 does not name, as the severe organic traumatic psychosyndrome of point 196 b. -/
def severePsychosyndrome : Damage := { inList := true, inArticle2 := false }

/-- An invalid of group I with that one damage after a head wound, wholly unable to care for themselves, in constant need of care. -/
def witness : Situation :=
  { group := 1, damages := [severePsychosyndrome], whollyUnable := true, needsConstantCare := true, excluded := false }

theorem law_applies : firstDegree.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => by cases h
  | tail _ h => cases h

theorem rulebook_applies : secondDegree.applies witness := by
  refine ⟨⟨rfl, severePsychosyndrome, List.Mem.head _, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [secondDegree, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => by cases h
  · intro ⟨d, hd, h⟩
    cases hd with
    | head => cases h
    | tail _ hd => cases hd
  · exact fun h => absurd h.1 (by decide)

theorem collide : Collide firstDegree secondDegree witness :=
  ⟨law_applies, rulebook_applies, fun _ ⟨h, h'⟩ => by rw [h] at h'; cases h'⟩

/-- **BIH-2700.** The law puts the invalid of the witness into the first degree, the rulebook into the second. A bylaw against its
law: no rule settles it. -/
theorem conflict : GenuineConflict firstDegree secondDegree :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails firstDegree secondDegree witness :=
  (superior_beats_posterior (a := firstDegree) (b := secondDegree) rfl (by decide) (fun h => h) (fun h => h)
    law_applies rulebook_applies).2

/-- Control: with a further damage beside the one of čl. 3, čl. 2 st. 2 opens the first degree and nothing collides. -/
theorem no_collision_with_further_damage (s : Situation) (h : 2 ≤ s.damages.length) : ¬ Collide firstDegree secondDegree s :=
  fun hc => hc.2.1.2 furtherDamages (by simp [secondDegree]) ⟨h, hc.1.1.2.1, hc.1.1.2.2⟩

/-- Control: if only the damages of čl. 2 st. 1 counted as making a person wholly unable (the closer rules čl. 55 st. 1 of the law
leaves to the Minister read as deciding that), nothing would collide. Not taken: the law asks what the person can do, and čl. 2 st. 2
of the rulebook itself knows persons unable to meet any basic need without such a damage. -/
theorem no_conflict_if_list_decides :
    ¬ GenuineConflict { firstDegree with scope := fun s => firstDegree.scope s ∧ ∃ d ∈ s.damages, d.inArticle2 = true }
      secondDegree :=
  fun ⟨_, hg⟩ => hg.1.2.1.2 namedDamage (by simp [secondDegree]) hg.1.1.1.2

end BihLaw.Findings.Bih2700CrossCheck
