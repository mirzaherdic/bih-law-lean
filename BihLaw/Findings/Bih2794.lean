import BihLaw.Findings.Bih2793

/-!
# BIH-2794: fines for a legal person from 200 KM (TK Zakon o javnom redu i miru čl. 9 st. 2, čl. 10) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-2003, with its twin BIH-2793, whose module holds the federal floor (čl. 22 st. 4 with 19 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices and the priority question.

**The cantonal law**: Zakon o javnom redu i miru, Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21 (amendments applied in `corpus/`).
* čl. 9 st. 1: 'Pravno lice, odgovorno lice u pravnom licu, imalac radnje ili lice kome je povjereno vođenje radnje, dužni su preduzimati mjere za
  održavanje javnog reda i mira u njihovim poslovnim prostorijama, kada je to moguće bez opasnosti za sebe ili drugog i slučajeve narušavanja javnog
  reda i mira odmah prijaviti policijskoj upravi ili službeniku policije.'
* čl. 9 st. 2: 'Pravno lice koje ne postupi po odredbama prethodnog stava, kaznit će se za prekršaj novčanom kaznom od 200 do 2.000 KM.'
* čl. 10: 'Za prekršaj iz člana 3. stav 1. tačke 7., 8., 10., 11., 14., 20., 21., 24., 26., 27. i 28. ovog Zakona, pravno lice kaznit će se novčanom
  kaznom od 200 do 2.000 KM …' Item 20: 'ko na javnom mjestu stvara nepotrebnu buku pojačanim radom motornog vozila, prijevozom, utovarom,
  istovarom …'
-/

namespace BihLaw.Findings.Bih2794

open BihLaw BihLaw.Patterns Bih2793

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article := article }

/-- The items of čl. 3 st. 1 for which čl. 10 fines a legal person. -/
def items10 : List Nat := [7, 8, 10, 11, 14, 20, 21, 24, 26, 27, 28]

/-- TK čl. 9 st. 2 (quoted above). Conditions: a legal person that broke a duty of st. 1. Allowed: 200 to 2.000 KM. -/
def cl9 : Norm Case Fine := fineRange (cantonalSource "čl. 9 st. 2") PremisesBreach 200 2000

/-- TK čl. 10 (quoted above). Conditions: a legal person, one of the listed items. Allowed: 200 to 2.000 KM. -/
def cl10 : Norm Case Fine := fineRange (cantonalSource "čl. 10") (fun c => c.item ∈ items10) 200 2000

/-- The witness in words: a company makes needless noise when unloading in a public place (item 20) and is fined 200 KM. TK čl. 10 allows that
amount; under ZP čl. 22 st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl10 floor :=
  genuine_of_minimum "Tuzlanski" rfl (itemCompany 20) rfl (by show 20 ∈ items10; decide) (by decide) (by decide)

/-- The same for čl. 9 st. 2: a company does not report a fight in its café and is fined 200 KM. -/
theorem conflict_9 : GenuineConflict cl9 floor :=
  genuine_of_minimum "Tuzlanski" rfl cafeCompany rfl ⟨rfl, Or.inr rfl⟩ (by decide) (by decide)

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl10 mitigationFloor :=
  genuine_of_minimum_mitigated "Tuzlanski" rfl { itemCompany 20 with mitigated := true } rfl rfl (by show 20 ∈ items10; decide)
    (by decide) (by decide)

end BihLaw.Findings.Bih2794
