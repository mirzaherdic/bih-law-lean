import BihLaw.Findings.Bih2101

/-!
# BIH-3707: "vanbračna zajednica" (Brčko Porodični zakon čl. 5 st. 1)

`definition_defect`, failure `indeterminate`; the Brčko counterpart of BIH-2101. Porodični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 23/07; no
amending act found). Formalized in MH-2458.

čl. 5 st. 1: "Vanbračna zajednica, u smislu ovog zakona, je zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici s drugim licima i koja traje najmanje tri godine ako
nemaju djecu ili kraće ako je u njoj rođeno zajedničko dijete."

It is the law's only definition of the term. Čl. 209 st. 1 and 240 st. 1 send back to it; čl. 86 st. 3 and 87 st. 4 ask five years of such a union and define none; čl. 208 and 212 end
maintenance when a (new) one is founded.

**The same structure as FBiH čl. 3.** The definition is built on the thing type, the readings and the meanings of `BihLaw.Findings.Bih2101`, with this law's source and words. The wording
differs in two places, and neither changes the conditions of the witness:
* 's drugim licima' for 'sa drugom osobom';
* three years 'ako nemaju djecu': with a common child less is enough, so the condition on time is 'three years or a common child', as in FBiH čl. 3. Read literally it leaves open the couple
  whose children are not common ones; the persons of the witness have no children.

**The witness.** A man lives in a community of life with two unmarried women, each for more than three years, without children. 'The first union is a vanbračna zajednica and the second is not'
satisfies čl. 5 st. 1, and so does the opposite; 'neither is' does not (`no_least`).

**The readings.** `defect` rests on `definisano`: the inner 'vanbračnoj zajednici' has the sense čl. 5 gives the term 'u smislu ovog zakona'. If any factual union bars the other, the meaning
is fixed and neither qualifies (`factual_determined`). If the union that met the conditions first bars the later one, as a marriage does by čl. 21, all is decided but two that met them on the
same day (`earlier_decides`, `earlier_tie`); čl. 5 has no such rule.
-/

namespace BihLaw.Findings.Bih3707

open BihLaw BihLaw.Definitions BihLaw.Findings.Bih2101

def pzBrcko (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

/-- Čl. 5 st. 1. The meaning: a community of life of a woman and a man, three years or a common child, neither married to another person, and (by the reading `r`) neither in another
vanbračna zajednica. -/
def cl5 (r : Citanje) : Definition Term Slucaj :=
  { term := .vanbracnaZajednica, source := pzBrcko "čl. 5 st. 1", scope := "u smislu ovog zakona",
    quote := "Vanbračna zajednica, u smislu ovog zakona, je zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici s drugim licima i koja traje najmanje tri godine ako nemaju djecu ili kraće ako je u njoj rođeno zajedničko dijete.",
    meaning := (cl3 r).meaning }

def union (r : Citanje) : DefinitionSet Term Slucaj :=
  { defs := [cl5 r],
    defined := fun t => ⟨cl5 r, List.mem_singleton.2 rfl, by cases t; rfl⟩,
    readings := [
      { words := "vanbračnoj zajednici s drugim licima", source := pzBrcko "čl. 5 st. 1",
        taken := match r with
          | .definisano => "the term in the sense čl. 5 st. 1 itself gives it"
          | .faktickaZajednica => "any community of life with another person, also one that does not meet čl. 5"
          | .ranijaIskljucuje => "the defined term, but only a union that met the conditions no later bars this one",
        why := "'u smislu ovog zakona' fixes the term for the whole law, čl. 5 included. The factual reading would let a union of a few weeks end one of many years. A priority of the earlier union is natural (čl. 21 has it for marriage, čl. 212 speaks of founding a 'novu' union), but čl. 5 does not state it." },
      { words := "zajednica života žene i muškarca", source := pzBrcko "čl. 5 st. 1",
        taken := "a fact of each union; a person can have two at once",
        why := "a court may hold that parallel relationships are no community of life; the law does not say so, and by excluding who is in another vanbračna zajednica čl. 5 supposes that a second community of life can exist" },
      { words := "najmanje tri godine ako nemaju djecu ili kraće ako je u njoj rođeno zajedničko dijete", source := pzBrcko "čl. 5 st. 1",
        taken := "three years, or a common child",
        why := "'zajedničko dijete' in the second limb shows which children the first means; the persons of the witness have none, so its meaning does not affect the result" }] }

/-- The meanings that satisfy čl. 5 st. 1 are those that satisfy the FBiH definition. -/
theorem satisfied_iff_fbih (r : Citanje) (m : Term → Slucaj → Bool) : (union r).Satisfied m ↔ (vanbracna r).Satisfied m := by
  constructor
  · intro h d hd
    rw [List.mem_singleton.1 hd]
    exact h (cl5 r) (List.mem_singleton.2 rfl)
  · intro h d hd
    rw [List.mem_singleton.1 hd]
    exact h (cl3 r) (List.mem_singleton.2 rfl)

/-- **The defect.** Two meanings satisfy čl. 5 st. 1 and differ on the man's first union. -/
theorem defect : DefinitionIndeterminate (union .definisano) :=
  indeterminate_of ((satisfied_iff_fbih _ _).2 (prednost_ok true)) ((satisfied_iff_fbih _ _).2 (prednost_ok false)) .vanbracnaZajednica slucajPrve (by decide)

/-- There is no least meaning to fall back on. -/
theorem no_least : NoLeastMeaning (union .definisano) := fun m ⟨hm, hl⟩ =>
  Bih2101.no_least m ⟨(satisfied_iff_fbih _ _).1 hm, fun m' h' => hl m' ((satisfied_iff_fbih _ _).2 h')⟩

/-! ## The other readings -/

theorem factual_determined : (union .faktickaZajednica).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ (cl5 .faktickaZajednica) (List.mem_singleton.2 rfl)).trans (h₂ (cl5 .faktickaZajednica) (List.mem_singleton.2 rfl)).symm

theorem earlier_decides {m₁ m₂ : Term → Slucaj → Bool} (h₁ : (union .ranijaIskljucuje).Satisfied m₁) (h₂ : (union .ranijaIskljucuje).Satisfied m₂)
    (x : Slucaj) (hx : x.ova.ispunjenoDana ≠ x.druga.ispunjenoDana) : m₁ .vanbracnaZajednica x = m₂ .vanbracnaZajednica x :=
  ranija_decides ((satisfied_iff_fbih _ _).1 h₁) ((satisfied_iff_fbih _ _).1 h₂) x hx

theorem earlier_tie : DefinitionIndeterminate (union .ranijaIskljucuje) :=
  indeterminate_of ((satisfied_iff_fbih _ _).2 (ranijaPa_ok true)) ((satisfied_iff_fbih _ _).2 (ranijaPa_ok false)) .vanbracnaZajednica ⟨prvaVeza, prvaVeza, true⟩ (by decide)

end BihLaw.Findings.Bih3707
