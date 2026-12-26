import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2468: damage done to the Indirect Taxation Authority by several employees whose shares cannot be determined: joint and several liability (rulebook čl. 89 st. 3) vs equal parts (Zakon o radu u institucijama BiH čl. 67 st. 3, 4)

Formalized in MH-1851. P = the rulebook (Službeni glasnik BiH 6/20), ZU = the law on the Authority (89/05), ZR = the labour law of the institutions.

* P čl. 89 st. 3: 'U slučaju kada nije moguće odrediti udio svakog zaposlenog u prouzrokovanoj šteti, smatra se da su solidarno odgovorni i štetu
  nadoknađuju u jednakim dijelovima.'
* ZR čl. 67 st. 3: 'Ako se za svakog zaposlenika ne može utvrditi dio štete koju je on prouzrokovao, smatra se da su svi zaposlenici podjednako
  odgovorni i štetu naknađuju u jednakim dijelovima.' St. 4: 'Ako je više zaposlenika prouzrokovalo štetu krivičnim djelom s umišljajem, za štetu
  odgovaraju solidarno.'
* ZU čl. 34 st. 4: 'Na zaposlenike se primjenjuju odredbe Zakona o radu u institucijama BiH, osim ako nije drugačije propisano ovim zakonom ili
  Zakonom o sistemu indirektnog oporezivanja …'. ZU čl. 64 st. 1 makes the employee liable and is silent on several of them.

Readings.
* `Solidarity.towardsAuthority` (taken): 'solidarno odgovorni' means that the creditor may claim the whole from any of them; the equal parts are what each
  bears in the end. ZR itself uses the word so: st. 4 sets 'solidarno' against the 'jednakim dijelovima' of st. 3. If the rulebook's second half limited the
  Authority's claim too, 'solidarno' would do nothing and nothing would collide (`no_collision_if_parts_only`).
* **Delegation.** ZU čl. 64 st. 2 leaves to the rulebook the *procedure* for establishing the liability. Čl. 57 st. 4 adds 'ostala pitanja disciplinske i
  materijalne odgovornosti', which names no rule on how much each debtor owes. ZR gives way to what ZU or the system law provides (`yields`), and neither
  provides anything on this; the rulebook is not one of them.
-/

namespace BihLaw.Findings.Bih2468

open BihLaw

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def labourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- Damage to the Authority, caused at work with intent or gross negligence (P čl. 89 st. 1, ZR čl. 67 st. 1). Amounts in fening. -/
structure Damage where
  amount : Nat
  /-- how many employees without civil servant status caused it together -/
  workers : Nat
  /-- each one's share can be determined -/
  sharesKnown : Bool
  /-- caused by an intentional criminal offence (ZR čl. 67 st. 4) -/
  intentionalCrime : Bool

inductive Solidarity where
  | towardsAuthority
  | partsOnly

/-- P čl. 89 st. 3 (quoted above). Conditions: several employees; shares that cannot be determined. Conduct: the sum the Authority claims from one of
them. -/
def jointLiability (r : Solidarity) : Norm Damage Nat :=
  { source := rulebook "čl. 89 st. 3"
    enacted := 20200205
    scope := fun d => 2 ≤ d.workers ∧ d.sharesKnown = false
    deontic := .permission fun d claim => match r with
      | .towardsAuthority => claim ≤ d.amount
      | .partsOnly => claim * d.workers ≤ d.amount }

/-- ZR čl. 67 st. 3 (quoted above), applied through ZU čl. 34 st. 4. Conditions: several employees; shares that cannot be determined. Exception: st. 4,
an intentional criminal offence. Compliant: no more than an equal part is claimed from one employee. -/
def equalParts : Norm Damage Nat :=
  { source := labourLaw "čl. 67 st. 3"
    scope := fun d => 2 ≤ d.workers ∧ d.sharesKnown = false
    exceptions := [{ source := labourLaw "čl. 67 st. 4", holds := fun d => d.intentionalCrime = true }]
    yields := fun src => src.act = "Zakon o Upravi za indirektno oporezivanje" ∨
      src.act = "Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini"
    deontic := .duty fun d claim => claim * d.workers ≤ d.amount }

/-- Damage of 3.000 KM by three employees. -/
def witness : Damage := ⟨300000, 3, false, false⟩

/-- Witness: three employees cause damage of 3.000 KM by gross negligence, their shares cannot be determined and two of them cannot pay. The rulebook lets
the Authority claim the whole from the third; by the labour law that one owes 1.000 KM. A bylaw against a law. -/
theorem conflict : GenuineConflict (jointLiability .towardsAuthority) equalParts := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨⟨by decide, rfl⟩, ?_⟩, 300000,
    (by decide : 300000 ≤ 300000), (by decide : ¬ 300000 * 3 ≤ 300000)⟩, unsettled_of_rank_ne (by decide) (fun h => h) ?_⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h => cases h
  · intro h
    exact h.elim (by decide) (by decide)

/-- If the rulebook limited the Authority to equal parts too, nothing would collide. -/
theorem no_collision_if_parts_only (d : Damage) : ¬ Collide (jointLiability .partsOnly) equalParts d :=
  fun ⟨_, _, _, h, h'⟩ => h' h

/-- Control: for an intentional criminal offence the labour law has joint liability too (st. 4). -/
theorem no_collision_crime (r : Solidarity) (d : Damage) (h : d.intentionalCrime = true) : ¬ Collide (jointLiability r) equalParts d :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) h

end BihLaw.Findings.Bih2468
