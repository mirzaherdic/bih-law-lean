import BihLaw.Defeasible

/-!
# BIH-2928: a minor of 14 or 15 with a category D weapon is fined (Kanton Sarajevo, weapons law čl. 76 st. 1 tač. o) vs only educational measures may be imposed (FBiH Zakon o prekršajima čl. 41 st. 1)

Formalized in MH-2684. **The cantonal law** (Službene novine Kantona Sarajevo 18/26):
* čl. 76 st. 1: 'Novčanom kaznom od 500,00 do 1.000,00 KM kaznit će se za prekršaj fizičko lice: … o) prekršajno odgovorno maloljetno lice koje nabavi, drži i nosi oružje kategorije D suprotno odredbama člana 35. ovog zakona, odnosno roditelj, …'
* čl. 35: the persons of čl. 7 st. 4 may acquire, hold and carry category D weapons without approval or report.
* čl. 7 st. 4: 'Oružje kategorije D mogu nabavljati, držati i nositi samo lica starija od 18 godina, osim članova sportskih streljačkih organizacija za oružje iz člana 6. stav (1) tačka e) al. 4) i 5) ovog zakona, a izuzetno sprejeve za omamljivanje mogu
  nabavljati, držati i nositi lica starija od 16 godina, …'

**The federal Zakon o prekršajima** (ZP; Službene novine Federacije BiH 63/14, 19/25):
* čl. 41 st. 1: 'Maloljetniku koji je u vrijeme izvršenja prekršaja navršio 14 a nije navršio 16 godina života (mlađi maloljetnik) mogu se izreći samo odgojne mjere.' The measures are listed in čl. 43; a fine is none of them.
* čl. 41 st. 2: a minor of 16 or 17 may be given educational measures or the sanctions of čl. 21 st. 1, a fine among them.
* čl. 40 st. 2: against a minor under 14 no misdemeanour proceedings may be started or conducted.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

Modelling choices.
* **'Prekršajno odgovorno'** is read as the ZP uses liability: 'Odgovornost za prekršaj pretpostavlja izvršenu ili propuštenu protivpravnu skrivljenu radnju' (čl. 2 st. 2), which čl. 40 st. 1 applies to minors, and proceedings are open from 14 (čl. 40 st. 2). Čl. 41 then
  chooses the sanction for a minor who is liable; it does not say that one of 14 or 15 is not. The words so read have their use: they leave out children under 14 and minors without fault. The narrower reading, a minor who may be fined, is a control (`no_collision_if_finable`).
* **What the cantonal fine leaves to the court** is written widely: any fine up to 1.000 KM (mitigation, ZP čl. 19), the fine in a conditional sentence (čl. 25), or a reprimand (čl. 27). None of them is an educational measure, so the clash does not depend on them.
* **Discontinuation** (ZP čl. 20: the unlawful state removed or the damage made good before the hearing) is an exception of the duty to punish.
* **Čl. 41 st. 1 is a limit**: it is kept also when nothing is imposed.
* **The confiscation of the weapon** that čl. 76 st. 2 orders beside the fine is a protective measure and meets the same limit; it is left out, and nothing here rests on it. The fine of the parent in the same item agrees with ZP čl. 40 st. 8.
* **Priority.** Two legal orders: neither *specialis* nor *posterior* orders them. Čl. 113 st. 2 is written as `overrides`; it names the law to apply, but across legal orders it does not make the pair settled (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih2928

open BihLaw

/-- Category D (čl. 6 st. 1 tač. e), as far as čl. 7 st. 4 tells the kinds apart. -/
inductive Weapon where
  /-- item 2, sprays -/
  | spray
  /-- items 4 and 5, weak bows and crossbows, airsoft and paintball -/
  | sporting
  /-- items 1, 3 and 6: weak stun guns, cold weapons, starting pistols -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- completed years at the time of the act -/
  age : Nat
  /-- an unlawful act done with fault (ZP čl. 2 st. 2, 3) -/
  atFault : Bool
  weapon : Weapon
  /-- member of a sports shooting organisation (čl. 7 st. 4) -/
  clubMember : Bool
  /-- 'nabavi, drži i nosi' -/
  acquires : Bool
  holds : Bool
  carries : Bool
  /-- the unlawful state was voluntarily removed, or the damage made good, before the hearing (ZP čl. 20) -/
  putRight : Bool
  deriving DecidableEq, Repr

/-- The penal answers to a misdemeanour for which a fine is laid down; amounts in KM. -/
inductive Penal where
  | fine (km : Nat)
  /-- ZP čl. 25: a fine determined and not carried out for now -/
  | conditional (km : Nat)
  /-- ZP čl. 27 -/
  | reprimand
  deriving DecidableEq, Repr

/-- The court's decision. -/
structure Decision where
  penal : Option Penal
  educational : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- liable for a misdemeanour as the ZP uses the word: from 14, with fault -/
  | liable
  /-- one on whom a fine may be imposed: from 16 (ZP čl. 41 st. 2) -/
  | finable
  deriving DecidableEq, Repr

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 76 st. 1 tač. o" }

def zpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Čl. 7 st. 4 with čl. 35: who may acquire, hold and carry the weapon. -/
def Allowed (s : Case) : Prop :=
  18 ≤ s.age ∨ (s.weapon = .sporting ∧ s.clubMember = true) ∨ (s.weapon = .spray ∧ 16 ≤ s.age)

def Liable (r : Reading) (s : Case) : Prop :=
  s.atFault = true ∧ 14 ≤ s.age ∧ (r = .finable → 16 ≤ s.age)

/-- A fine of at most 1.000 KM, plain, mitigated or conditional, or a reprimand. -/
def FineOrMilder : Option Penal → Prop
  | some (.fine n) => n ≤ 1000
  | some (.conditional n) => n ≤ 1000
  | some .reprimand => True
  | none => False

/-- ZP čl. 20. -/
def discontinued : Exception Case := { source := zpSource "čl. 20", holds := fun s => s.putRight = true }

/-- Čl. 76 st. 1 tač. o (quoted above). Conditions: a minor; liable for a misdemeanour; acquires, holds and carries a category D weapon; contrary to čl. 35 with čl. 7 st. 4. Asked for: the fine, or what the ZP lets the court impose in its place. -/
def cantonal (r : Reading) : Norm Case Decision :=
  { source := ksSource
    scope := fun s => s.age < 18 ∧ Liable r s ∧ (s.acquires = true ∧ s.holds = true ∧ s.carries = true) ∧ ¬ Allowed s
    exceptions := [discontinued]
    deontic := .duty fun _ c => FineOrMilder c.penal }

/-- ZP čl. 41 st. 1 (quoted above). Conditions: 14 or 15 at the time of the misdemeanour, a culpable act. Asked for: nothing but educational measures. -/
def federal : Norm Case Decision :=
  { source := zpSource "čl. 41 st. 1"
    scope := fun s => 14 ≤ s.age ∧ s.age < 16 ∧ s.atFault = true
    overrides := fun src => src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ c => c.penal = none }

theorem unsettled (r : Reading) : ¬ Settled (cantonal r) federal ∧ ¬ Settled federal (cantonal r) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- A boy or girl of 15, no member of a club, buys a flick knife, keeps it and carries it in town. -/
def witness : Case := ⟨15, true, .other, false, true, true, true, false⟩

/-- The witness in words: a minor of 15 knowingly buys, keeps and carries a cold weapon that only persons over 18 may have, and does nothing to put it right. The cantonal law has the court fine them; the federal law allows the court educational measures only. -/
theorem conflict : GenuineConflict (cantonal .liable) federal := by
  refine ⟨witness, ⟨⟨⟨by decide, ⟨rfl, by decide, fun h => Reading.noConfusion h⟩, ⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩, ?_⟩, unsettled .liable⟩
  · rintro (h | h | h)
    · exact absurd h (by decide)
    · exact Weapon.noConfusion h.1
    · exact Weapon.noConfusion h.1
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => Bool.noConfusion h
  · rintro ⟨p, _⟩ ⟨h₁, h₂⟩
    cases (show p = none from h₂)
    exact h₁

/-! ## Controls -/

/-- If 'prekršajno odgovorno' meant only minors who may be fined, the two rules would never meet. -/
theorem no_collision_if_finable (s : Case) : ¬ Collide (cantonal .finable) federal s :=
  fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h.2.1.1.2.1 (h.1.1.2.1.2.2 rfl))

/-- For minors of 16 and 17 nothing collides (ZP čl. 41 st. 2 allows a fine). -/
theorem no_collision_from_16 (r : Reading) (s : Case) (h16 : 16 ≤ s.age) : ¬ Collide (cantonal r) federal s :=
  fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h.2.1.1.2.1 h16)

/-- Nor where the court discontinues the proceedings under ZP čl. 20. -/
theorem no_collision_if_discontinued (r : Reading) (s : Case) (h : s.putRight = true) : ¬ Collide (cantonal r) federal s :=
  fun hc => hc.1.2 discontinued (List.mem_singleton.2 rfl) h

end BihLaw.Findings.Bih2928
