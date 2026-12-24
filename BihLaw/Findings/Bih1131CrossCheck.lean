import BihLaw.Defeasible

/-!
# BIH-1131, cross-check (MH-1231)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts read whole: Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni
i Hercegovini (Službeni glasnik BiH 63/08); Zakon o srednjem strukovnom obrazovanju i obuci u Županiji
Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 2/25), its scope, definitions, čl. 16 and
transitional articles.

**Claim.** The advisory council every vocational school forms is chosen from representatives of the local labour market
(state čl. 18 st. 1); in the canton it must also have representatives of the school and of the town or municipality as
permanent members (čl. 16 st. 2).

## Readings

* *One council.* The council of cantonal čl. 16 st. 1 ('svaka ustanova … osniva općinsko/gradsko savjetodavno vijeće')
  is the council of state čl. 18 st. 1 ('Svaka škola formira savjetodavno vijeće'): each school forms it, it has the
  same tasks in the same words (state čl. 18 st. 2, cantonal čl. 16 st. 3: planning the content of the programmes, advice
  on all questions of practical training, stronger links between the school and the local labour market), and its composition is laid down in the
  school's statute in both. State čl. 24 required the cantonal laws to be aligned with the state law. A school that
  formed two councils with the same tasks would escape the collision, but neither law provides for a second one.
* *'Izabrano je od predstavnika lokalnog tržišta rada'* says from whom the members are chosen: all of them. The statute
  regulates the composition (čl. 18 st. 2) within that limit. Read as 'among others', the sentence would exclude nobody
  and a mixed council would meet both.
* A member is counted by the body the member represents in the council.
* The cantonal council of čl. 16 st. 4–6 (state čl. 5 st. 2) is another body and is not modelled.
-/

namespace BihLaw.Findings.Bih1131CrossCheck

/-- A school and where it works. -/
structure Skola where
  /-- An institution of secondary vocational education and training: state čl. 2 tač. b, cantonal čl. 3 st. 1 tač. b
  (the two definitions agree). -/
  srednjaStrucna : Bool
  /-- It works in the Županija Zapadnohercegovačka (cantonal čl. 1). -/
  uZupaniji : Bool

/-- Whom a member of the council represents. -/
inductive Predstavnik where
  /-- 'predstavnik lokalnog tržišta rada' -/
  | trzisteRada
  /-- the school -/
  | skola
  /-- the town or municipality -/
  | gradOpcina
  /-- another interested party -/
  | drugaStrana
  deriving DecidableEq, Repr

/-- The composition the school gives its advisory council. -/
structure Sastav where
  stalni : List Predstavnik
  privremeni : List Predstavnik

/-- State čl. 18 st. 1: "Svaka škola formira savjetodavno vijeće. Savjetodavno vijeće izabrano je od predstavnika
lokalnog tržišta rada koje je u vezi sa obrazovanjem određenih profila zanimanja." It binds every school of secondary
vocational education in BiH (čl. 1, čl. 2 tač. b); čl. 24 extends it to the cantonal laws. The council has members and
each represents the local labour market. -/
def drzavni : Norm Skola Sastav :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 63/08", article := "čl. 18 st. 1" },
    scope := fun s => s.srednjaStrucna = true,
    deontic := .duty fun _ c =>
      c.stalni ++ c.privremeni ≠ [] ∧ ∀ p ∈ c.stalni ++ c.privremeni, p = .trzisteRada }

/-- Cantonal čl. 16 st. 2 with st. 1: "Općinsko/gradsko savjetodavno vijeće sastavljeno je od predstavnika ustanove za
srednje strukovno obrazovanje i obuku, grada/općine i predstavnika lokalnog tržišta rada kao stalnih članova te
predstavnika svih zainteresiranih strana, kada se za to pokaže potreba, kao privremeni članovi." Each of the three
is represented among the permanent members; other interested parties sit only as temporary members, where needed. -/
def kantonalni : Norm Skola Sastav :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
                gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := "čl. 16 st. 2" },
    enacted := 20250131,
    scope := fun s => s.srednjaStrucna = true ∧ s.uZupaniji = true,
    deontic := .duty fun _ c =>
      .skola ∈ c.stalni ∧ .gradOpcina ∈ c.stalni ∧ .trzisteRada ∈ c.stalni ∧ .drugaStrana ∉ c.stalni }

/-- Any vocational school of the canton: both laws tell it how to compose its advisory council. The cantonal law puts
a representative of the school among the permanent members, and the state law admits only representatives of the local
labour market. The narrower and later cantonal law does not displace the state law: specialis and posterior work
within one legal order, and neither text yields. -/
theorem conflict : GenuineConflict drzavni kantonalni := by
  refine ⟨⟨true, true⟩, ⟨⟨by simp [drzavni], by simp [drzavni]⟩,
    ⟨by simp [kantonalni], by simp [kantonalni]⟩, ?_⟩, ?_⟩
  · intro c ⟨⟨_, hall⟩, ⟨hsk, _⟩⟩
    have h := hall .skola (List.mem_append.2 (Or.inl hsk))
    cases h
  · exact unsettled_of_order_ne (by simp [drzavni, kantonalni]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih1131CrossCheck
