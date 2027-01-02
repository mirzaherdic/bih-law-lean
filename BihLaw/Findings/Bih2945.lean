import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2945: reactivating a deactivated firearm in Srednjobosanski kanton: fine of 100–500 KM (čl. 73 st. 1 tač. c, čl. 27 st. 8) vs 50–500 KM (čl. 74 st. 1 tač. e, čl. 29 st. 12)

Formalized in MH-3880. Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments are applied in `corpus/`).

**The text.**
* čl. 27 st. 8 and čl. 29 st. 12, the same sentence: 'Ne smije se osposobljavati vatreno oružje koje je onesposobljeno za upotrebu.'
* čl. 73 st. 1 tač. c: 'Novčanom kaznom u iznosu od 100,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice: … ako osposobi za upotrebu vatreno
  oružje koje je bilo onesposobljeno [stav (8) člana 27. ovoga zakona]'
* čl. 74 st. 1 tač. e: 'Novčanom kaznom u iznosu od 50,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice: … ako postupi protivno odredbama
  stavova (4), (5), (6), (8), (9), (11) i (12) člana 29. ovoga zakona'

**Modelling choices.**
* Situation: a natural person who did or did not reactivate a deactivated firearm. Conduct: the fine, in KM.
* **One misdemeanour.** Both articles forbid the same act of the same person on the same thing, so it is one prohibition stated twice
  (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act'). An inference; as two misdemeanours each range would bound its own
  fine (FBiH Zakon o prekršajima čl. 24 st. 1) and nothing would collide (`no_collision_if_two`).
* A range bounds the court and leaves it the amount within. The ceilings are equal; the floors differ. Čl. 74 is the permission, čl. 73 the duty. Read as
  two duties only, both are met from 100 KM up (`shared_range`).
* **Mitigation** (FBiH Zakon o prekršajima čl. 19) lets a fine go below a floor: an `Exception` of both; the witness has no mitigating circumstances.
* **Čl. 27 is about old and trophy weapons.** Were its st. 8 limited to them, čl. 73 tač. c would be the narrower rule and prevail for them
  (`settled_if_old_weapons_only`), and nothing would collide for others. Not taken: st. 7 of that article says 'Oružje iz stava (1)' where it means
  them, st. 8 says 'vatreno oružje' without more, and čl. 73 tač. c repeats that. An inference, and the main objection.
* The paragraphs of čl. 29 listed in tač. e are different rules, compared one by one. Compared whole, tač. c would be the narrower and prevail
  (`settled_if_compared_whole`).
* Both articles order the confiscation of the weapon (čl. 73 st. 2, čl. 74 st. 2), so only the fine is in issue.
-/

namespace BihLaw.Findings.Bih2945

/-- A person before the misdemeanour court under čl. 73 or 74. -/
structure Case where
  /-- 'fizičko lice'. -/
  naturalPerson : Bool
  /-- Made a deactivated firearm fit for use again. -/
  reactivated : Bool
  /-- The weapon is old or trophy (čl. 27 st. 1). -/
  oldOrTrophy : Bool
  /-- Broke another paragraph of čl. 29 that tač. e names, such as st. 11 (not reporting a deactivated weapon). -/
  otherBreach29 : Bool
  /-- No graver consequences and mitigating circumstances (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool
  deriving DecidableEq, Repr

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- FBiH Zakon o prekršajima čl. 19: 'propisana kazna može se ublažiti tako što će se izreći kazna ispod najmanje mjere kazne propisane za taj prekršaj'. -/
def mitigation : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 19" }
    holds := fun s => s.mitigating = true }

/-- čl. 73 st. 1 tač. c with čl. 27 st. 8 (quoted above). Conditions encoded: a natural person, a deactivated firearm made fit for use. Compliant: a fine
of 100 to 500 KM. -/
def range73 : Norm Case FineKM :=
  { source := src "čl. 73 st. 1 tač. c, čl. 27 st. 8"
    scope := fun s => s.naturalPerson = true ∧ s.reactivated = true
    exceptions := [mitigation]
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 500 }

/-- čl. 74 st. 1 tač. e with čl. 29 st. 12 (quoted above). Conditions encoded: the same. Allowed: a fine of 50 to 500 KM. -/
def range74 : Norm Case FineKM :=
  { source := src "čl. 74 st. 1 tač. e, čl. 29 st. 12"
    scope := fun s => s.naturalPerson = true ∧ s.reactivated = true
    exceptions := [mitigation]
    deontic := .permission fun _ c => 50 ≤ c ∧ c ≤ 500 }

/-- A man who makes a deactivated pistol, neither old nor a trophy, fire again; no mitigating circumstances. -/
def witness : Case :=
  { naturalPerson := true, reactivated := true, oldOrTrophy := false, otherBreach29 := false, mitigating := false }

theorem not_mitigated {n : Norm Case FineKM} (hn : n.exceptions = [mitigation]) {s : Case} (hs : s.mitigating = false) :
    ∀ e ∈ n.exceptions, ¬ e.holds s := by
  intro e he hx
  rw [hn] at he
  have : e = mitigation := by simpa using he
  subst this
  exact Bool.noConfusion (hs.symm.trans hx)

theorem collide : Collide range74 range73 witness :=
  ⟨⟨⟨rfl, rfl⟩, not_mitigated rfl rfl⟩, ⟨⟨rfl, rfl⟩, not_mitigated rfl rfl⟩,
    60, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: a man makes a deactivated pistol fire again. Čl. 27 st. 8 and čl. 29 st. 12 forbid that in the same sentence, and the penal
articles punish the breach of each. A fine of 60 KM is within čl. 74 and below the floor of čl. 73. One act, the same conditions, no clause on
priority: the conflict is genuine. -/
theorem conflict : GenuineConflict range74 range73 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls and readings not taken -/

/-- Read as duties only, both ranges are met by every fine from 100 to 500 KM. -/
theorem shared_range (c : Nat) : ((100 ≤ c ∧ c ≤ 500) ∧ (50 ≤ c ∧ c ≤ 500)) ↔ (100 ≤ c ∧ c ≤ 500) := by omega

/-- With mitigating circumstances neither floor binds. -/
theorem no_collision_if_mitigated (s : Case) (h : s.mitigating = true) : ¬ Collide range74 range73 s :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) h

/-- čl. 73 st. 1 tač. c if čl. 27 st. 8 spoke of old and trophy weapons only. -/
def range73Old : Norm Case FineKM := { range73 with scope := fun s => range73.scope s ∧ s.oldOrTrophy = true }

/-- Then čl. 73 is the narrower rule and prevails for those weapons. The main objection. -/
theorem settled_if_old_weapons_only : Settled range73Old range74 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, witness, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 74 st. 1 tač. e with all the paragraphs it names. -/
def range74Whole : Norm Case FineKM :=
  { range74 with scope := fun s => s.naturalPerson = true ∧ (s.reactivated = true ∨ s.otherBreach29 = true) }

/-- Compared whole, čl. 73 tač. c is the narrower rule and prevails. -/
theorem settled_if_compared_whole : Settled range73 range74Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, { witness with reactivated := false, otherBreach29 := true }, ⟨rfl, Or.inr rfl⟩,
      fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A fine fixed for one of two misdemeanours: `under73` tells which article it is fixed under. -/
structure Fixing where
  under73 : Bool
  amount : Nat

def range73IfTwo : Norm Case Fixing :=
  { source := range73.source, scope := range73.scope, exceptions := range73.exceptions
    deontic := .duty fun _ f => f.under73 = true → 100 ≤ f.amount ∧ f.amount ≤ 500 }

def range74IfTwo : Norm Case Fixing :=
  { source := range74.source, scope := range74.scope, exceptions := range74.exceptions
    deontic := .permission fun _ f => f.under73 = false ∧ 50 ≤ f.amount ∧ f.amount ≤ 500 }

/-- As two misdemeanours, each with its own fine, nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range74IfTwo range73IfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2945
