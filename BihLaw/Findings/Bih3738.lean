import BihLaw.Findings.Bih3727

/-!
# BIH-3738 (rejected): Brčko legal person as employer: fine for a safety breach from 300 KM (Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 69 st. 1) vs no fine under 500 KM for a legal person (Zakon o prekršajima Brčko distrikta BiH čl. 12 st. 4)

Rejected in MH-2471: settled for the safety law, which is both the special and the later one.

* Safety law (20/13, adopted 24. 7. 2013) čl. 69 st. 1: 'Novčanom kaznom od 300 do 3.000 KM kaznit će se za prekršaj poslodavac ako: …'. 7/21 did not touch it.
* Misdemeanour law ("ZP") čl. 12 st. 4 in force: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovorno lice u pravnom licu i preduzetnika u iznosu nižem od 50,00 KM, a za
  pravno lice u iznosu nižem od 500,00 KM.'
* The same paragraph in 24/07 (adopted 26. 6. 2007; then st. 3, read in the Assembly's PDF): 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 20 KM, za odgovorno lice u pravnom licu u
  iznosu nižem od 50 KM, a za pravno lice u iznosu nižem od 500 KM.'

**When does the limit of 500 KM date from? 2007.** 6/22 čl. 1 replaced st. 4 to 7 as a whole. In st. 4 it raised the figure for a natural person and added the entrepreneur; for a legal person it printed the same
500 KM again. A figure is dated by the act that set it, and an amendment that left the amount alone does not count (docs/method/conflicts--fines-and-penalties.md, MH-1894). That a paragraph printed
again in full is such an amendment for the part it repeats is an inference. So the Assembly made the lower range in 2013 with the limit already in force, by a later law on one field
(`settled`). If 6/22 is taken to have enacted the limit anew, the conflict would be genuine (`genuine_if_enacted_anew`).

St. 3 (from 29/16: with mitigating circumstances the court may go down 'do visine propisane stavom 4') is a power to go below a range, not a floor under it; two permissions do not clash
(`no_collision_with_mitigation`). Čl. 93 st. 2 ends contrary provisions of other laws only on procedure before other bodies. Whether čl. 12 st. 4 speaks to the court at all need not be decided.
-/

namespace BihLaw.Findings.Bih3738

/-- An offender against a law of the District. -/
structure Case where
  /-- A legal person (otherwise a natural person, a responsible person or an entrepreneur). -/
  legalPerson : Bool
  /-- An employer that committed one of the breaches of čl. 69 st. 1 of the safety law. -/
  safetyBreach : Bool
  deriving Repr, DecidableEq

/-- Safety law čl. 69 st. 1 (quoted above). Condition: an employer, a listed breach. Allowed: 300 to 3.000 KM. Dated by its adoption, the earliest day possible. -/
def safetyRange : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
                gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article := "čl. 69 st. 1" }
    enacted := 20130724
    scope := fun c => c.safetyBreach = true
    deontic := .permission fun _ f => 300 ≤ f ∧ f ≤ 3000 }

def zpSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- ZP čl. 12 st. 4 (quoted above), read as binding the court. Every misdemeanour. Only the figure for a legal person is modelled. Dated by the last day of 2007, since the day of publication was not found. -/
def floor : Norm Case Nat :=
  { source := zpSource "čl. 12 st. 4"
    enacted := 20071231
    scope := fun _ => True
    deontic := .duty fun c f => c.legalPerson = true → 500 ≤ f }

/-- A company does not mark danger spots (čl. 69 st. 1 tač. e). -/
def witness : Case := { legalPerson := true, safetyBreach := true }

/-- A fine of 400 KM is allowed by one and too low for the other. -/
theorem collide : Collide safetyRange floor witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
   400, ⟨by decide, by decide⟩, fun h => absurd (h rfl) (by decide)⟩

theorem narrower : MoreSpecific safetyRange floor :=
  ⟨fun _ _ => trivial, { witness with safetyBreach := false }, trivial, fun h => Bool.noConfusion h⟩

/-- The special and later safety law prevails. -/
theorem settled : Settled safetyRange floor :=
  Bih3727.settled_of_later (by decide) rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => narrower.2.elim fun t ht => ht.2 (h.1 t ht.1)) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict safetyRange floor :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- The reading not taken: 6/22 (adopted 9. 2. 2022) enacted the limit anew. -/
def floorAnew : Norm Case Nat := { floor with enacted := 20220209 }

theorem genuine_if_enacted_anew : GenuineConflict safetyRange floorAnew :=
  ⟨witness, collide, unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- ZP čl. 12 st. 3: with mitigating circumstances the court may lower the fine as far as st. 4 allows. -/
def mitigation : Norm Case Nat :=
  { source := zpSource "čl. 12 st. 3"
    enacted := 20160727
    scope := fun _ => True
    deontic := .permission fun c f => c.legalPerson = true → 500 ≤ f }

theorem no_collision_with_mitigation (c : Case) : ¬ Collide safetyRange mitigation c := fun h => h.2.2

end BihLaw.Findings.Bih3738
