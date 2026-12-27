import BihLaw.Defeasible

/-!
# BIH-3370, second formalization (MH-2492)

Written from the claim and the articles alone. Čl. 410 st. 3 of the FBiH law on criminal procedure tells the court what to do
when it finds after the main trial that the accused acted while insane: a judgment that says so, and a separate decision
placing the person compulsorily in a health institution for six months. The European Convention čl. 5 st. 1 forbids every
deprivation of liberty outside its list; for a person who is not convicted, the ground that fits is tač. e, 'mentalno
oboljelih osoba'.

The insanity of st. 3 is a state at the time of the act (Krivični zakon FBiH čl. 36 st. 1: 'u vrijeme učinjenja krivičnog
djela', also from a 'privremene duševne bolesti'). St. 3 says nothing of the person's health at the time of the judgment.
The conditions for compulsory placement stand in st. 1, as conditions of the prosecutor's proposal in the indictment.
Whether they are also a condition of the court's decision is a question of reading: `no_conflict_if_conditions_at_judgment`
proves that nothing collides if they are.
-/

namespace BihLaw.Findings.Bih3370CrossCheck

/-- The court is about to decide after the main trial. -/
structure Situation where
  /-- The prosecutor proposed in the indictment that the court find insanity and order the placement (st. 1). -/
  proposalInIndictment : Bool
  /-- "postoje zakonom određeni uvjeti za određivanje prisilnog smještaja" when the indictment was filed (st. 1). -/
  conditionsAtIndictment : Bool
  /-- The same conditions at the time of the judgment (serious mental disorder and the danger from it: Zakon o zaštiti
  osoba sa duševnim smetnjama čl. 22 st. 1). -/
  conditionsAtJudgment : Bool
  mainTrialHeld : Bool
  /-- "sud … utvrdi da je optuženi počinio protivpravno djelo u stanju neuračunljivosti" (st. 3). -/
  foundActedInsane : Bool
  /-- Mentally ill now, at the time of the judgment (Convention čl. 5 st. 1 tač. e). -/
  mentallyIllNow : Bool
  /-- One of the other persons of tač. e: spreading an infectious disease, alcoholic, drug addict, vagrant. -/
  otherPersonOfE : Bool
  /-- Tač. a: detention after conviction by a competent court. -/
  convicted : Bool
  /-- Tač. b, c, d or f: disobeying a court order or securing an obligation; bringing a suspect before the court; a minor's
  supervision; unlawful entry, deportation or extradition. -/
  groundBCDF : Bool
  /-- The measure is taken in the procedure the law lays down. -/
  lawfulProcedure : Bool
  /-- BiH has derogated from čl. 5 in a war or other public danger (čl. 15). -/
  derogation : Bool
  deriving Repr, DecidableEq

/-- The decision: the months of compulsory placement ordered; 0 when none is. -/
structure Decision where
  months : Nat
  deriving Repr, DecidableEq

def procedureSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 410 st. 3" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := article }

/-- Čl. 410 st. 3 (as replaced by 9/09 čl. 137): "Ako sud nakon provedene glavne rasprave utvrdi da je optuženi počinio
protivpravno djelo u stanju neuračunljivosti donijet će presudu kojom se utvrđuje da je optuženi učinio protivpravno djelo u
stanju neuračunljivosti i posebnim rješenjem će mu se privremeno odrediti prisilni smještaj u zdravstvenoj ustanovi u trajanju
od šest mjeseci." The proposal of st. 1 and its conditions when it was made are in `scope`: st. 3 answers that proposal. -/
def placement : Norm Situation Decision :=
  { source := procedureSource
    scope := fun s => s.proposalInIndictment = true ∧ s.conditionsAtIndictment = true ∧ s.mainTrialHeld = true ∧
      s.foundActedInsane = true
    deontic := .duty fun _ d => d.months = 6 }

/-- Some ground of the list in čl. 5 st. 1 covers the person. -/
def Ground (s : Situation) : Prop :=
  s.convicted = true ∨ s.groundBCDF = true ∨ s.mentallyIllNow = true ∨ s.otherPersonOfE = true

/-- Convention čl. 5 st. 1: "Svako ima pravo na slobodu i sigurnost ličnosti. Niko ne smije biti lišen slobode izuzev u niže
navedenim slučajevima i u skladu sa zakonom propisanim postupkom: … e. zakonitog lišenja slobode osoba da bi se spriječilo
širenje neke zarazne bolesti, pritvaranja mentalno oboljelih osoba, alkoholičara ili narkomana ili skitnica". Čl. 15 st. 1
allows a derogation. The courts apply the Convention directly (BiH Constitution čl. II st. 2, 6: "svi sudovi … primjenjuju"),
and it has "prioritet nad svim ostalim zakonima" (`outranks`). -/
def liberty : Norm Situation Decision :=
  { source := conventionSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [⟨conventionSource "čl. 15 st. 1", fun s => s.derogation = true⟩]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s d => 0 < d.months → Ground s ∧ s.lawfulProcedure = true }

/-- The accused acted in a temporary mental illness. When the indictment was filed they were still seriously ill and dangerous;
treated since, they are well when the court gives judgment. They are not convicted, and no other ground of čl. 5 fits. -/
def witness : Situation :=
  { proposalInIndictment := true, conditionsAtIndictment := true, conditionsAtJudgment := false, mainTrialHeld := true
    foundActedInsane := true, mentallyIllNow := false, otherPersonOfE := false, convicted := false, groundBCDF := false
    lawfulProcedure := true, derogation := false }

theorem no_ground : ¬ Ground witness := by
  intro h; rcases h with h | h | h | h <;> cases h

theorem unsettled : ¬ Settled placement liberty ∧ ¬ Settled liberty placement :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide placement liberty witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, ?_⟩
  · intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h
  · intro d h
    have h6 : d.months = 6 := h.1
    exact no_ground (h.2 (by omega)).1

/-- **BIH-3370.** On the words of st. 3 the court must order six months of placement for the person who has recovered; čl. 5
st. 1 forbids any, because no ground of its list covers someone who is neither convicted nor ill. -/
theorem conflict : GenuineConflict placement liberty :=
  ⟨witness, collide, unsettled⟩

/-- The Convention is the norm to apply (BiH Constitution čl. II st. 2). -/
theorem convention_superior : PrevailsBy .superior liberty placement :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- St. 3 read with the conditions of st. 1 at the time of the judgment ('prisilni smještaj' as the placement 'osobe sa težim
duševnim smetnjama', st. 1; Zakon o zaštiti osoba sa duševnim smetnjama čl. 3 tač. 12, čl. 22 st. 1). -/
def placementIfConditionsNow : Norm Situation Decision :=
  { placement with scope := fun s => placement.scope s ∧ s.conditionsAtJudgment = true }

/-- Control: on that reading nothing collides, since whoever meets those conditions is mentally ill now. -/
theorem no_conflict_if_conditions_at_judgment (s : Situation) (hill : s.conditionsAtJudgment = true → s.mentallyIllNow = true)
    (hproc : s.lawfulProcedure = true) : ¬ GenuineConflictAt placementIfConditionsNow liberty s := by
  intro hg
  have hi := hill hg.1.1.1.2
  exact hg.1.2.2 ⟨6⟩ ⟨rfl, fun _ => ⟨Or.inr (Or.inr (Or.inl hi)), hproc⟩⟩

/-- Control: an accused still ill at the judgment can be placed under both norms. -/
theorem no_conflict_if_still_ill (s : Situation) (hi : s.mentallyIllNow = true) (hproc : s.lawfulProcedure = true) :
    ¬ GenuineConflictAt placement liberty s := by
  intro hg
  exact hg.1.2.2 ⟨6⟩ ⟨rfl, fun _ => ⟨Or.inr (Or.inr (Or.inl hi)), hproc⟩⟩

end BihLaw.Findings.Bih3370CrossCheck
