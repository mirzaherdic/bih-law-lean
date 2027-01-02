import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2784: an owner in Tuzlanski kanton who does not ask before its expiry for the replacement of a weapon document issued under earlier rules: fined 1.000–1.500 KM (čl. 74 st. 1 tač. u) vs 200–500 KM (čl. 76 st. 1 item п)

Formalized in MH-1987. Zakon o oružju i municiji, Službene novine Tuzlanskog kantona 3/25 (in force 19. 3. 2025), 10/26 (in force 18. 7. 2026), applied in `corpus/`.

**The text.**
* čl. 74 st. 1: 'Novčanom kaznom od 1.000,00 KM do 1.500,00 KM kaznit će se fizička osoba za prekršaj, ako: … u) ne podnese zahtjev za zamjenu isprava o
  oružju do isteka roka naznačenog u ispravi (članak 83.)'.
* čl. 76 st. 1: 'Novčanom kaznom od 200,00 KM do 500,00 KM kaznit će se fizička osoba za prekršaj, ako: … п) прије датума истека важности исправе о оружју не
  поднесе захтјев за замјену исправе о оружју (члан 83. став (7)).' Item п was added by 10/26 čl. 11, which did not touch čl. 74.
* čl. 83 st. 1: 'Isprave o oružju izdate prema ranijim propisima važe do isteka roka naznačenog u ispravi.' St. 2: the owner 'dužan je prije isteka roka važenja
  isprava o oružju podnijeti zahtjev za izdavanje oružnog lista'. St. 7: who does not ask 'prije datuma isteka važnosti isprave' gets a misdemeanour order
  and 30 days to ask.

**Modelling choices.**
* Situation: a natural person who owns a weapon with a document, after 18. 7. 2026 (before that day item п did not exist). Conduct: the fine, in KM.
* **One misdemeanour described twice** (`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act"). The day 'naznačen u ispravi' is the day on which
  the document expires (čl. 83 st. 1), so both points name one omission of one person, the breach of čl. 83 st. 2. St. 7, which item п cites, only says what follows
  from it. FBiH Zakon o prekršajima čl. 24 joins fines for several misdemeanours; here there is one. Were they two: `no_collision_if_two`.
* Weapon licences and approvals issued under this law do not expire (čl. 25 st. 1, 2; a collector's permit does, čl. 31 st. 3, but čl. 83 is not about it), and the persons of čl. 83 st. 4, whose document expired earlier, have a time limit of
  their own (31. 12. 2028) that is not 'naznačen u ispravi'. Both are outside both points.
* The ranges do not meet, so both are duties of whoever fixes the fine.
* Mitigation (FBiH Zakon o prekršajima čl. 19) lowers a floor: an `Exception` of both ranges. The witness has no such circumstances.
* **Priority.** One act and the same conditions: neither *specialis* nor *posterior* orders them. A court may think that 10/26 meant item п to replace tač. u, but 10/26 says
  nothing of tač. u, and the rule on later laws does not work inside one act. If the amendment counted as a later law, item п would prevail
  (`settled_if_amendment_were_later_law`): the main objection.
-/

namespace BihLaw.Findings.Bih2784

/-- The fine for an owner of a weapon, after 18. 7. 2026. -/
structure Case where
  /-- 'fizička osoba'. -/
  naturalPerson : Bool
  /-- The document was issued under earlier rules and names the day on which it expires (čl. 83 st. 1). -/
  earlierDocument : Bool
  /-- That day has passed. -/
  expired : Bool
  /-- The owner asked for the replacement before that day. -/
  askedInTime : Bool
  /-- No graver consequences and mitigating circumstances (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool
  deriving DecidableEq, Repr

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- FBiH Zakon o prekršajima čl. 19: 'propisana kazna može se ublažiti tako što će se izreći kazna ispod najmanje mjere kazne propisane za taj prekršaj'. -/
def mitigation : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 19" }
    holds := fun s => s.mitigating = true }

/-- The omission: no request by the day on which the earlier document expired. -/
def Omitted (s : Case) : Prop :=
  s.naturalPerson = true ∧ s.earlierDocument = true ∧ s.expired = true ∧ s.askedInTime = false

/-- čl. 74 st. 1 tač. u (quoted above). Compliant: a fine from 1.000 to 1.500 KM. -/
def range74 : Norm Case FineKM :=
  { source := src "čl. 74 st. 1 tač. u"
    enacted := 20250319
    scope := Omitted
    exceptions := [mitigation]
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 1500 }

/-- čl. 76 st. 1 item п (quoted above). Compliant: a fine from 200 to 500 KM. -/
def range76 : Norm Case FineKM :=
  { source := src "čl. 76 st. 1 item п"
    enacted := 20260718
    scope := Omitted
    exceptions := [mitigation]
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 500 }

/-- An owner whose old licence expired on 1. 9. 2026 without a request, with no mitigating circumstances. -/
def witness : Case :=
  { naturalPerson := true, earlierDocument := true, expired := true, askedInTime := false, mitigating := false }

theorem not_mitigated {n : Norm Case FineKM} (hn : n.exceptions = [mitigation]) : ∀ e ∈ n.exceptions, ¬ e.holds witness := by
  intro e he hx
  rw [hn] at he
  have : e = mitigation := by simpa using he
  subst this
  exact Bool.noConfusion hx

/-- No fine lies in both ranges. -/
theorem ranges_disjoint (c : Nat) : ¬ ((1000 ≤ c ∧ c ≤ 1500) ∧ (200 ≤ c ∧ c ≤ 500)) := by omega

theorem collide : Collide range74 range76 witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl⟩, not_mitigated rfl⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, not_mitigated rfl⟩, ranges_disjoint⟩

/-- The witness in words: a hunter's weapon licence from the earlier law expires on 1 September 2026 and the hunter has not asked for a new one. Čl. 74 st. 1 tač. u
asks for a fine of at least 1.000 KM, čl. 76 st. 1 item п for one of at most 500 KM, for the same omission. One act, the same conditions, no clause on priority:
the conflict is genuine. -/
theorem conflict : GenuineConflict range74 range76 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- An owner who asked in time falls under neither point. -/
theorem no_collision_if_asked (s : Case) (h : s.askedInTime = true) : ¬ Collide range74 range76 s := by
  intro hc
  have h' : s.askedInTime = false := hc.1.1.2.2.2
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Item п as if 10/26 were a later law of its own. -/
def range76Later : Norm Case FineKM :=
  { range76 with source := { range76.source with act := "Zakon o izmjenama i dopunama Zakona o oružju i municiji" } }

/-- If the amendment counted as a later law, item п would prevail. -/
theorem settled_if_amendment_were_later_law : Settled range76Later range74 := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (Nat.lt_irrefl _)
    · cases h
    · exact h

/-- Which point a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under74
  | under76
  deriving DecidableEq, Repr

/-- The fines fixed for each of two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1). -/
abbrev Fines := Offence → FineKM

def range74IfTwo : Norm Case Fines :=
  { source := range74.source, scope := range74.scope, exceptions := range74.exceptions
    deontic := .duty fun _ f => 1000 ≤ f .under74 ∧ f .under74 ≤ 1500 }

def range76IfTwo : Norm Case Fines :=
  { source := range76.source, scope := range76.scope, exceptions := range76.exceptions
    deontic := .duty fun _ f => 200 ≤ f .under76 ∧ f .under76 ≤ 500 }

/-- On the reading not taken (two misdemeanours, each with its own fine) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range74IfTwo range76IfTwo s := by
  intro ⟨_, _, h⟩
  exact h (fun o => match o with | .under74 => 1000 | .under76 => 200) ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

end BihLaw.Findings.Bih2784
