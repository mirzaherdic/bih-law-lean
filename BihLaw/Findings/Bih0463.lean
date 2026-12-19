import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0463: the rješenje on the conditions of space, staff and equipment for a university-clinical hospital founded jointly by Županija Posavska and the Federation: issued by the cantonal minister (ŽP Zakon o zdravstvenoj zaštiti čl. 38 st. 2 with čl. 33 st. 2) vs by the federal minister (FBiH Zakon o zdravstvenoj zaštiti čl. 57 st. 2 with čl. 53 st. 3)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-614.

Dates and wording.
* Cantonal čl. 38 st. 2 is in the 6/03 text (in force on the eighth day after the issue of 3 December 2003, čl. 136):
  'Rješenje iz stavka 1. ovog članka za zdravstvene ustanove u smislu članka 33. stavak 2.,3., 4. i 5. ovoga Zakona
  donosi županijski ministar zdravstva, rada i socijalne politike.' 7/26 čl. 12 (issue of 5 June 2026, in force
  13 June 2026, 7/26 čl. 29) replaced only the minister's title by 'ministar' (the 'ministar zdravstva i socijalne
  politike Županije', čl. 23 st. 4, 7/26) and left the reference as it was.
* Cantonal čl. 33 was replaced as a whole by 13/19 čl. 8 (issue of 4 December 2019, in force on the eighth day after
  publication, 13/19 čl. 21: 12 December 2019), which wrote st. 2 'Jedna ili više Županija i Federacija, zajedno, mogu
  biti osnivači sveučilišno-kliničke bolnice i zavoda.' (7/26 čl. 9 changed only st. 4). In the 6/03 text, st. 2 to 5 had
  been the Županija's own institutions, institutions founded with other counties, the municipality's and the private
  ones; there was no paragraph on joint founding with the Federation.
* Federal čl. 57 st. 2 is the text of 46/10 (in force on the eighth day after its publication of 2 August 2010,
  čl. 249). Čl. 53 was replaced as a whole by the Zakon o dopuni 75/13 (issue of 27 September 2013, in force the day
  after publication, its čl. 2); its st. 3, read here, is on joint founding. No transitional article of the federal law
  (čl. 235–249) orders the cantons to align their laws.
* So the cantonal reference has named the jointly founded university-clinical hospital since 12 December 2019, and the
  cantonal legislature re-enacted čl. 38 st. 2 in 2026 with the reference unchanged. The witness is of later in 2026,
  when all of these wordings govern.

The reading of the reference (`Reading`). 'članka 33. stavak 2.,3., 4. i 5.' is read as the paragraphs of čl. 33 as
they now stand (`Reading.current`, the reading taken): a reference is to the text in force, and the legislature amended
this very paragraph in 2026 without changing it. Read as the categories of the 2003 paragraphs (`Reading.text2003`),
the reference names no jointly founded hospital, čl. 38 st. 2 does not reach it, and nothing collides
(`no_collision_text2003`). Whether the reference was meant to follow the 2019 renumbering is a doubt stated in
`explanation`; the reference also is no mechanical error of the kind `findings/lint.json` records (it names existing
paragraphs that fit the sentence).

Why both texts govern the case.
* The cantonal law governs health care on the Županija's territory (čl. 1); čl. 38 st. 1 bars any health institution
  from starting work 'dok tijelo nadležno za poslove zdravstva, utvrđeno ovim Zakonom, ne donese rješenje o ispunjenju
  propisanih uvjeta glede prostora, kadra i medicinsko-tehničke opreme', and st. 2 names that body for the institutions of
  čl. 33 st. 2 to 5. Čl. 39 extends it to an extension or change of activity.
* The federal law governs health care in the whole Federation (čl. 1); čl. 57 st. 1 lets an institution work only once
  'nadležno ministarstvo zdravstva rješenjem utvrdi da su ispunjeni uslovi', and st. 2 names the federal minister for the
  institutions of čl. 53 st. 2 and 3, st. 3 the competent cantonal minister for those of čl. 53 st. 4 to 6 (čl. 58 extends
  it to an extension or change of activity).
* The two rješenja are one act: the finding that the institution meets the conditions of space, staff and equipment
  for its activity. A hospital founded jointly by the Županija and the Federation in the Županija is under both.

Why no reconciling rule decides.
* Two legal orders: *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`); the 2010 federal law
  being later than the 2003 cantonal paragraph does not settle it. Neither text defers: cantonal čl. 38 names the body
  'utvrđeno ovim Zakonom', and federal čl. 57 has no proviso for cantonal law. `yields` stays unset. No constitutional
  priority clause is encoded (`outranks` unset), as in BIH-0458 and BIH-0461.

Modelling choices.
* Situation: the category of founder of čl. 33 (cantonal) and čl. 53 (federal), for an institution in the Županija.
  Conduct: the body that issues the rješenje on the conditions.
* Each text names one body ('donosi ministar', 'rješenjem utvrđuje federalni ministar'), so each is a duty on the conduct
  and the kind is `duty_conflict` (it was recorded as a `permission_conflict`; as in BIH-0461 the duty reading is the
  narrower one the texts give).
* No jointly founded hospital exists or is planned in the Županija: the case is legal but hypothetical (severity low).
-/

namespace BihLaw.Findings.Bih0463

open BihLaw

/-- The founder category of a health institution in the Županija (cantonal čl. 33 st. 2–5, federal čl. 53 st. 2–6). -/
inductive Founder where
  /-- One or more cantons (here the Županija) and the Federation together: a university-clinical hospital or zavod
  (cantonal čl. 33 st. 2, federal čl. 53 st. 3). -/
  | jointWithFederation
  /-- The Federation alone: a federal zavod (federal čl. 53 st. 2). -/
  | federation
  /-- The Županija (cantonal čl. 33 st. 3, federal čl. 53 st. 4). -/
  | canton
  /-- A city or municipality (cantonal čl. 33 st. 4, federal čl. 53 st. 5). -/
  | cityOrMunicipality
  /-- Domestic or foreign natural or legal persons (cantonal čl. 33 st. 5, federal čl. 53 st. 6). -/
  | privatePerson
  deriving DecidableEq, Repr

/-- A health institution in the Županija that asks for the rješenje on the conditions to start work. -/
structure Institution where
  founder : Founder
  deriving Repr

/-- The bodies that could issue the rješenje. -/
inductive Body where
  /-- The ministar zdravstva i socijalne politike Županije (cantonal čl. 23 st. 4). -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- Who issues the rješenje. -/
structure Issuance where
  issuedBy : Body
  deriving DecidableEq, Repr

/-- Two readings of 'članka 33. stavak 2.,3., 4. i 5.' in cantonal čl. 38 st. 2. -/
inductive Reading where
  /-- The paragraphs of čl. 33 as replaced by 13/19 (st. 2 the jointly founded hospital, st. 3 the Županija's, st. 4
  the city's and municipality's, st. 5 the private institutions). -/
  | current
  /-- The categories of the 6/03 paragraphs (the Županija's own, joint with other counties, the municipality's, the
  private ones): no joint founding with the Federation. -/
  | text2003
  deriving DecidableEq, Repr

/-- Whether an institution is one 'u smislu članka 33. stavak 2.,3., 4. i 5.' on a reading. -/
def Reading.named : Reading → Founder → Bool
  | .current, .federation => false
  | .current, _ => true
  | .text2003, .canton => true
  | .text2003, .cityOrMunicipality => true
  | .text2003, .privatePerson => true
  | .text2003, _ => false

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal law čl. 38 st. 2 (6/03, 7/26): "Rješenje iz stavka 1. ovog članka za zdravstvene ustanove u smislu članka
33. stavak 2.,3., 4. i 5. ovoga Zakona donosi ministar.", with st. 1 ("Zdravstvena ustanova ne može početi s radom, dok
tijelo nadležno za poslove zdravstva, utvrđeno ovim Zakonom, ne donese rješenje o ispunjenju propisanih uvjeta glede
prostora, kadra i medicinsko-tehničke opreme.") and čl. 33 st. 2 (13/19): "Jedna ili više Županija i Federacija,
zajedno, mogu biti osnivači sveučilišno-kliničke bolnice i zavoda."

Conditions encoded: an institution of čl. 33 st. 2 to 5 (on reading `r`). Compliant: the cantonal minister issues the
rješenje. -/
def cantonalRjesenje (r : Reading) : Norm Institution Issuance :=
  { source := cantonSrc "čl. 38 st. 2"
    scope := fun i => r.named i.founder = true
    deontic := .duty fun _ x => x.issuedBy = .cantonalMinister }

/-- Federal law čl. 57 st. 2: "Ispunjenost uslova za zdravstvene ustanove iz člana 53. st. 2. i 3. ovog zakona
rješenjem utvrđuje federalni ministar.", with čl. 53 st. 3: "Jedan ili više kantona i Federacija, zajedno, mogu biti
osnivači: univerzitetske-kliničke bolnice i zavoda."

Conditions encoded: a federal zavod or an institution founded jointly by cantons and the Federation. Compliant: the
federal minister issues the rješenje. -/
def federalRjesenje : Norm Institution Issuance :=
  { source := fbihSrc "čl. 57 st. 2"
    scope := fun i => i.founder = .federation ∨ i.founder = .jointWithFederation
    deontic := .duty fun _ x => x.issuedBy = .federalMinister }

/-- Federal law čl. 57 st. 3: "Ispunjenost uslova za zdravstvene ustanove iz člana 53. st. 4., 5. i 6. ovog zakona
rješenjem utvrđuje nadležni kantonalni ministar." (control) -/
def federalCantonalRjesenje : Norm Institution Issuance :=
  { source := fbihSrc "čl. 57 st. 3"
    scope := fun i => i.founder = .canton ∨ i.founder = .cityOrMunicipality ∨ i.founder = .privatePerson
    deontic := .duty fun _ x => x.issuedBy = .cantonalMinister }

/-- Witness: a university-clinical hospital in the Županija founded by the Županija and the Federation together. -/
def witness : Institution := { founder := .jointWithFederation }

theorem collide : Collide (cantonalRjesenje .current) federalRjesenje witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    fun x ⟨h1, h2⟩ => by
      have e : Body.cantonalMinister = Body.federalMinister := h1.symm.trans h2
      exact Body.noConfusion e⟩

/-- The witness in words: in 2026 the Skupština Županije Posavske and the Parliament of the Federation found together a
university-clinical hospital in the Županija (cantonal čl. 33 st. 2, federal čl. 53 st. 3), which asks for the rješenje
that it meets the conditions of space, staff and equipment to start work. Under cantonal čl. 38 st. 2 the cantonal
minister issues it; under federal čl. 57 st. 2 the federal minister. One rješenje cannot be issued by both as the
competent body. The norms are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (cantonalRjesenje .current) federalRjesenje :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading that the reference names the 2003 categories, the joint hospital is outside cantonal čl. 38 st. 2
and nothing collides anywhere. -/
theorem no_collision_text2003 (i : Institution) : ¬ Collide (cantonalRjesenje .text2003) federalRjesenje i := by
  intro ⟨⟨hc, _⟩, ⟨hf, _⟩, _⟩
  have hc' : Reading.named .text2003 i.founder = true := hc
  rcases hf with h | h <;> rw [h] at hc' <;> exact Bool.noConfusion hc'

/-- Control: for the Županija's, a city's or municipality's and private institutions the cantonal rule and federal
čl. 57 st. 3 name the same body (the cantonal minister); nothing collides. -/
theorem cantonal_categories_agree (r : Reading) (i : Institution) :
    ¬ Collide (cantonalRjesenje r) federalCantonalRjesenje i :=
  fun ⟨_, _, h⟩ => h ⟨.cantonalMinister⟩ ⟨rfl, rfl⟩

/-- Control: an institution of the Županija alone is under cantonal čl. 38 st. 2 but not federal st. 2. -/
theorem no_collision_canton (r : Reading) : ¬ Collide (cantonalRjesenje r) federalRjesenje { founder := .canton } := by
  intro ⟨_, ⟨hf, _⟩, _⟩
  rcases hf with h | h <;> exact Founder.noConfusion h

end BihLaw.Findings.Bih0463
