import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3531: a parent who by threats makes their child beg: six months to five years (RS čl. 187 st. 2) vs at least eight years as trafficking in children (čl. 146 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* The two bands share no sentence, so both norms are duties.
* Which is special: neither. Čl. 187 asks for no transport, keeping or purpose; čl. 146 is met before any begging and for other purposes. If forcing a
  child to beg always were trafficking, čl. 187 would prevail (`settled_if_forcing_is_trafficking`); not taken: 'preveze', 'drži' and the purpose are
  conditions of their own.
* 'Preveze' and 'drži' name no trafficker by trade: čl. 146 says 'ko', and st. 2 counts abuse of 'odnosa povjerenja, zavisnosti', which a parent has.
* Mitigation matters here, unlike in the FBiH pair: it can bring eight years down to five, the ceiling of čl. 187. It is an exception, and the witness has no
  ground for it (`no_collision_if_mitigated`).
* One offence described twice, or two (čl. 56)? Read as one: the parent takes the child there by the threats that make it beg, one act against one child. The two articles stand in different
  chapters; if a court saw two offences, nothing would collide (`no_collision_if_two`). This is the main doubt.
-/

namespace BihLaw.Findings.Bih3531

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- One person's act against a child (čl. 123 st. 1 tač. 7: under eighteen). -/
structure Case where
  /-- The offender forces the child to beg ('prinuđava … na prosjačenje', čl. 187 st. 2). -/
  forcesToBeg : Bool
  /-- The offender ill-treats the child, forces it to excessive or unfit work, or for gain leads it to other harmful acts (čl. 187 st. 2). -/
  otherTreatment : Bool
  /-- The offender recruits, transports, transfers, hands over, sells, buys, mediates in a sale, hides, keeps or accepts the child (čl. 146 st. 1). -/
  trafficks : Bool
  /-- That is done for exploitation, forced begging included (čl. 146 st. 1). -/
  forExploitation : Bool
  /-- By force, serious threat, other coercion, deceit or another means of čl. 146 st. 2. -/
  byCoercion : Bool
  /-- Grievous injury or grave harm to health, or the child took to asocial behaviour (čl. 187 st. 3). -/
  grave187 : Bool
  /-- In an organised criminal group (čl. 146 st. 5). -/
  inGroup : Bool
  /-- An official on duty (čl. 146 st. 6). -/
  official : Bool
  /-- Grievous injury, grave harm to health or death (čl. 146 st. 7). -/
  grave146 : Bool
  /-- A ground for a milder sentence exists and the court uses it (čl. 53). -/
  mitigated : Bool

/-- Conduct: the prison sentence fixed for the act, in months. -/
abbrev Months := Nat

/-- Čl. 187 st. 2: 'Roditelj, usvojilac, staralac ili drugo lice koje zlostavlja dijete ili ga prinuđava na pretjeran rad ili rad koji ne odgovara uzrastu
maloljetnog lica ili na prosjačenje, ili ga iz koristoljublja navodi na vršenje drugih radnji koje su štetne za njegov razvoj, kazniće se kaznom zatvora
od šest mjeseci do pet godina.' Exception: the graver form of st. 3. -/
def begging : Norm Case Months :=
  { source := kzSource "čl. 187 st. 2"
    scope := fun s => s.forcesToBeg = true ∨ s.otherTreatment = true
    exceptions := [{ source := kzSource "čl. 187 st. 3", holds := fun s => s.grave187 = true }]
    deontic := .duty fun _ m => 6 ≤ m ∧ m ≤ 60 }

/-- The graver forms of trafficking in children (at least ten or twelve years) and mitigation: čl. 54 st. 1 tač. 2 'propisana kazna zatvora od osam
godina, kazna se može ublažiti do pet godina'. -/
def exceptions146 : List (Exception Case) :=
  [{ source := kzSource "čl. 146 st. 5", holds := fun s => s.inGroup = true },
   { source := kzSource "čl. 146 st. 6", holds := fun s => s.official = true },
   { source := kzSource "čl. 146 st. 7", holds := fun s => s.grave146 = true },
   { source := kzSource "čl. 53, čl. 54 st. 1 tač. 2", holds := fun s => s.mitigated = true }]

/-- Čl. 146 st. 1: 'Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi iskorištavanja ili
eksploatacije njegovog rada, … prisiljavanje na prosjačenje, …'; st. 2: 'Ko djelo iz stava 1. ovog člana izvrši primjenom sile, ozbiljne prijetnje ili
drugim oblicima prinude, dovođenjem u zabludu, … kazniće se kaznom zatvora najmanje osam godina.' At most thirty years (čl. 46 st. 1). -/
def trafficking : Norm Case Months :=
  { source := kzSource "čl. 146 st. 1, st. 2"
    scope := fun s => s.trafficks = true ∧ s.forExploitation = true ∧ s.byCoercion = true
    exceptions := exceptions146
    deontic := .duty fun _ m => 96 ≤ m ∧ m ≤ 360 }

/-- Witness: a parent by serious threats drives their child to another town to beg there and lives off what it gets. -/
def witness : Case :=
  { forcesToBeg := true, otherTreatment := false, trafficks := true, forExploitation := true, byCoercion := true,
    grave187 := false, inGroup := false, official := false, grave146 := false, mitigated := false }

/-- A neighbour on the street makes a child beg there and then, without taking or keeping it: čl. 187 only. -/
def onTheSpot : Case := { witness with trafficks := false, forExploitation := false }

/-- A child is by deceit driven to a town where it is to be forced to beg, and is found before that: čl. 146 only. -/
def notYetForced : Case := { witness with forcesToBeg := false }

theorem collide : Collide begging trafficking witness := by
  refine ⟨⟨Or.inl rfl, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [begging, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]
  · intro e he
    simp only [trafficking, exceptions146, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · intro c ⟨h₁, h₂⟩
    exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: a parent by serious threats drives their child to another town to beg and lives off what it gets. The parent forces the child to beg
(čl. 187 st. 2: at most five years) and transports and keeps it for forced begging by a serious threat (čl. 146 st. 2: at least eight). No graver form is
met and there is no ground for mitigation. Every sentence breaks one of the two ranges. -/
theorem conflict : GenuineConflict begging trafficking :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := onTheSpot) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := notYetForced) ⟨rfl, rfl, rfl⟩ (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Čl. 187 st. 2, only its alternative of begging. -/
def beggingAlone : Norm Case Months := { begging with scope := fun s => s.forcesToBeg = true }

/-- Compared on forced begging alone the conditions still cross. -/
theorem conflict_same_alternative : GenuineConflict beggingAlone trafficking :=
  ⟨witness, ⟨⟨rfl, collide.1.2⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := onTheSpot) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := notYetForced) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 187, begging, if whoever forces a child to beg always also keeps it for exploitation by coercion. -/
def beggingAlwaysTrafficking : Norm Case Months :=
  { begging with scope := fun s => s.forcesToBeg = true ∧ s.trafficks = true ∧ s.forExploitation = true ∧ s.byCoercion = true }

/-- Not taken: then čl. 187 would be the narrower rule and prevail. -/
theorem settled_if_forcing_is_trafficking : Settled beggingAlwaysTrafficking trafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, notYetForced, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 57 st. 5: were the daily begging a continued offence, čl. 187 would go up to seven and a half years, still below eight. -/
theorem ranges_apart_if_continued (m : Nat) : ¬ ((6 ≤ m ∧ m ≤ 90) ∧ (96 ≤ m ∧ m ≤ 360)) := by omega

/-- With a ground for mitigation čl. 146 st. 2 gives way to čl. 54 st. 1 tač. 2 and nothing collides: five years then meets both. -/
theorem no_collision_if_mitigated (s : Case) (h : s.mitigated = true) : ¬ Collide begging trafficking s :=
  not_collide_of_defeated_right
    ⟨{ source := kzSource "čl. 53, čl. 54 st. 1 tač. 2", holds := fun s => s.mitigated = true },
      by simp [trafficking, exceptions146], h⟩

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true begging) (ifTwo false trafficking) s := by
  intro ⟨_, _, h⟩
  exact h (true, 60) ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Bool.noConfusion h'⟩

end BihLaw.Findings.Bih3531
