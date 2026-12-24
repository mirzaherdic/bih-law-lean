import BihLaw.Defeasible

/-!
# BIH-1188, cross-check (MH-1241)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o prosvjetnoj inspekciji (Narodne novine Županije
Zapadnohercegovačke 7/14), read whole; Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije
BiH 73/14, 19/17), čl. 1–18, 24, 116–142, 153–179; Zakon o upravnom postupku (Službene novine Federacije BiH 2/98,
48/99, 61/22), čl. 1–5, 221–230; Okvirni zakon o osnovnom i srednjem obrazovanju (Službeni glasnik BiH 18/03),
čl. 56–59; Okvirni zakon o srednjem stručnom obrazovanju i obuci (63/08), čl. 9, 23.

**Claim.** The appeal against a cantonal education inspector's decision made under a federal or BiH law goes to the
cantonal Ministry (cantonal čl. 28 st. 1) and to the director of the Federal Administration (federal čl. 137 st. 2).

## Readings

* *'Žalba Ministarstvu'* (cantonal čl. 28 st. 1) names the body that decides, not the address for filing: under ZUP
  čl. 230 st. 1 an appeal is filed with the first-instance body. It speaks of every decision of the inspector, without
  regard to the law applied; čl. 4 st. 1 gives the inspector supervision over 'zakona i drugih propisa', whoever
  enacted them.
* *'Po federalnim ili propisima BiH'* (federal čl. 137 st. 2) covers each decision whose legal ground is a federal or a
  state act. Čl. 137 st. 2 has no reservation for other laws, while st. 1 and st. 3 have one, and st. 1 one for a
  *federal* law only.
* *Federal čl. 6 st. 1 and čl. 168 st. 3.* Čl. 6 st. 1 leaves out inspections 'organizirane na drugi način u skladu sa
  posebnim zakonima'; čl. 168 st. 3 brings an inspection placed inside another administrative body (as this one, in the
  cantonal Ministry) back under the law 'na način vršenja ovog inspekcijskog nadzora … ukoliko posebnim zakonom nije
  drugačije propisano'. The special law is read as one that can derogate from a federal law, so not a cantonal one:
  čl. 137 st. 2 is written for cantonal inspectors, whose bodies cantonal laws organise, and would be empty if those
  laws could displace it. No such federal law on education inspection is in the corpus. On the other reading the pair
  with ZUP čl. 224 st. 4 (`conflict_zup`), which has no reservation, still stands for decisions under federal laws.
* *State čl. 57 st. 2 (18/03)* itself sends a party dissatisfied with the decision on a complaint of a breach of the
  law's *principles* to 'nadležno ministarstvo'. Those decisions are taken out as an exception.

## Added after the comparison with the first module

The norms and `conflict` are as committed blind. The comparison led to a second look at 'propisi BiH', which neither
module had weighed. Elsewhere the federal law ties its concern with BiH acts to those 'kojim je utvrđeno da
inspekcijski nadzor provode entitetski inspekcijski organi' (čl. 6 st. 3; čl. 18 tač. 2, 8, 9, 10; čl. 49 st. 1; čl. 51
st. 2). State law 63/08, the witness's, leaves supervision to 'nadležne obrazovne vlasti' (čl. 23 st. 2). If čl. 137
st. 2 means 'propisi BiH' in that sense, the witness falls outside it (`no_collision_uzi`). Its words do not repeat
the limit, so the text leaves this open, and the finding stays a candidate. `conflict_zup` does not close the gap: it
needs a decision of an education inspector under a federal law, and the supervision of the federal laws tried (the ZUP
by the 'upravna inspekcija', its čl. 297 st. 3; the Zakon o radu by the labour inspector) belongs to another
inspection, to which cantonal čl. 23 has the education inspector report.
-/

namespace BihLaw.Findings.Bih1188CrossCheck

def zpi (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/14", article }

def zi (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

/-- The legal order of the act on which the decision is based. -/
inductive Propis where
  | kantonalni
  | federalni
  | drzavni
  deriving DecidableEq, Repr

/-- An appeal against a first-instance decision in inspection supervision. -/
structure Zalba where
  /-- The decision was made by the (chief) cantonal education inspector of the Županija (cantonal čl. 3, čl. 4 st. 3). -/
  prosvjetniInspektorZZH : Bool
  /-- It was made in supervision over the matters of cantonal čl. 4 st. 1 in a supervised institution (čl. 7). -/
  nadzorIzClana4 : Bool
  /-- The appeal is one the act allows, by an entitled person (cantonal čl. 28 st. 2). -/
  dopustena : Bool
  /-- The act on which the decision is based. -/
  propis : Propis
  /-- A special law able to derogate from the federal one organises the inspection otherwise or regulates it
  otherwise (federal čl. 6 st. 1, čl. 168 st. 3). -/
  posebniZakonDrugacije : Bool
  /-- The decision was given on a complaint of a breach of the principles of the framework law 18/03 (čl. 57 st. 1). -/
  prijavaKrsenjaPrincipa : Bool
  /-- The decision is one of a 'kantonalna uprava' within an administrative body, or of a unit outside its seat (ZUP
  čl. 224 st. 2 and 3). -/
  upravaUSastavuIliVanSjedista : Bool

/-- The body that decides the appeal. -/
inductive Organ where
  | ministarstvoZZH
  | direktorFederalneUprave
  | nadlezniFederalniOrgan
  | drugi
  deriving DecidableEq, Repr

/-- Cantonal čl. 28 st. 1: "Protiv rješenja inspektora može se izjaviti žalba Ministarstvu." Conditions: a decision of
the education inspector (čl. 3, 4 st. 3) in the supervision of čl. 4 st. 1, and an appeal by a person of st. 2. -/
def zalbaMinistarstvu : Norm Zalba Organ :=
  { source := zpi "čl. 28 st. 1",
    scope := fun s => s.prosvjetniInspektorZZH = true ∧ s.nadzorIzClana4 = true ∧ s.dopustena = true,
    deontic := .duty fun _ o => o = .ministarstvoZZH }

/-- Federal čl. 6 st. 1 ("osim inspekcija koje su na drugi način organizirane u skladu sa posebnim zakonima") with
čl. 168 st. 3 ("ukoliko posebnim zakonom nije drugačije propisano"). -/
def posebniZakon : Exception Zalba :=
  { source := zi "čl. 6 st. 1; čl. 168 st. 3", holds := fun s => s.posebniZakonDrugacije = true }

/-- State čl. 57 st. 2: "… ako stranka ne bude zadovoljna rješenjem, ona može podnijeti pritužbu nadležnom ministarstvu,
koje je obavezno pritužbu riješiti u roku od 30 dana." For decisions on complaints of st. 1. -/
def prituzbaMinistarstvu : Exception Zalba :=
  { source := okvirni "čl. 57 st. 2", holds := fun s => s.prijavaKrsenjaPrincipa = true }

/-- Federal čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po federalnim ili
propisima BiH rješava direktor Federalne uprave." The education inspector of the Županija is a cantonal inspector. -/
def zalbaDirektoru : Norm Zalba Organ :=
  { source := zi "čl. 137 st. 2",
    scope := fun s => s.prosvjetniInspektorZZH = true ∧ s.dopustena = true ∧
      (s.propis = .federalni ∨ s.propis = .drzavni),
    exceptions := [posebniZakon, prituzbaMinistarstvu],
    deontic := .duty fun _ o => o = .direktorFederalneUprave }

/-- ZUP čl. 224 st. 2 and 3: other bodies decide for administrations within a cantonal body and units outside its
seat. -/
def sastav : Exception Zalba :=
  { source := zup "čl. 224 st. 2 i 3", holds := fun s => s.upravaUSastavuIliVanSjedista = true }

/-- ZUP čl. 224 st. 4: "O žalbi protiv prvostepenih rješenja kantonalnih organa uprave i kantonalnih ustanova donesenih
na osnovu federalnih zakona i drugih federalnih propisa rješavaju nadležni federalni organ uprave odnosno federalna
ustanova iz odgovarajuće upravne oblasti." Any federal body meets it here, the director of the Federal Administration
among them. The laws of a canton choose the appeal body only for decisions under cantonal laws (čl. 222 st. 2 and 4,
čl. 224 st. 1). -/
def zalbaFederalnomOrganu : Norm Zalba Organ :=
  { source := zup "čl. 224 st. 4",
    scope := fun s => s.prosvjetniInspektorZZH = true ∧ s.dopustena = true ∧ s.propis = .federalni,
    exceptions := [sastav, prituzbaMinistarstvu],
    deontic := .duty fun _ o => o = .nadlezniFederalniOrgan ∨ o = .direktorFederalneUprave }

/-- The inspector orders a secondary vocational school to bring the part of the curriculum it drew up down to the 30 %
of state law 63/08 čl. 9 st. 2 (supervision by the competent education authorities: its čl. 23 st. 2). -/
def witness : Zalba :=
  { prosvjetniInspektorZZH := true, nadzorIzClana4 := true, dopustena := true, propis := .drzavni,
    posebniZakonDrugacije := false, prijavaKrsenjaPrincipa := false, upravaUSastavuIliVanSjedista := false }

/-- In `witness` the school's director appeals. The decision is the education inspector's, in supervision over how the
school works (cantonal čl. 4 st. 1), so the Ministry decides; its ground is a state law, so the director of the
Federal Administration decides. It answers no complaint of a breach of the principles of 18/03. The body is one or the
other. Specialis and posterior do not reach across the two legal orders, and neither norm yields. -/
theorem conflict : GenuineConflict zalbaMinistarstvu zalbaDirektoru := by
  refine ⟨witness, ⟨⟨by simp [zalbaMinistarstvu, witness], by simp [zalbaMinistarstvu]⟩,
    ⟨by simp [zalbaDirektoru, witness],
      by simp [zalbaDirektoru, posebniZakon, prituzbaMinistarstvu, witness]⟩, ?_⟩, ?_⟩
  · intro o ⟨h1, h2⟩
    rw [h1] at h2
    cases h2
  · exact unsettled_of_order_ne (by simp [zalbaMinistarstvu, zalbaDirektoru, zpi, zi]) (fun h => h) (fun h => h)

/-- A decision of the education inspector based on a federal law, if there is one (see the end of the notes above): ZUP čl. 224 st. 4 gives the appeal to a federal body, even if a special law took the
inspection out of the law on inspections. -/
theorem conflict_zup : GenuineConflict zalbaMinistarstvu zalbaFederalnomOrganu := by
  refine ⟨{ witness with propis := .federalni, posebniZakonDrugacije := true },
    ⟨⟨by simp [zalbaMinistarstvu, witness], by simp [zalbaMinistarstvu]⟩,
    ⟨by simp [zalbaFederalnomOrganu, witness],
      by simp [zalbaFederalnomOrganu, sastav, prituzbaMinistarstvu, witness]⟩, ?_⟩, ?_⟩
  · intro o ⟨h1, h2⟩
    rw [h1] at h2
    rcases h2 with h | h <;> cases h
  · exact unsettled_of_order_ne (by simp [zalbaMinistarstvu, zalbaFederalnomOrganu, zpi, zup])
      (fun h => h) (fun h => h)

/-- Under a cantonal law the two do not meet: the appeal then stays with the Ministry. -/
theorem no_collision_cantonal (s : Zalba) (h : s.propis = .kantonalni) :
    ¬ Collide zalbaMinistarstvu zalbaDirektoru s := by
  intro ⟨_, ⟨⟨_, _, hp⟩, _⟩, _⟩
  rw [h] at hp
  rcases hp with hp | hp <;> cases hp

/-- Added after the comparison. Federal čl. 137 st. 2 with 'propisi BiH' read as in čl. 6 st. 3 and čl. 51 st. 2:
`entitetskaInspekcija` says that the BiH act applied entrusts inspection to the entity inspection bodies. -/
def zalbaDirektoruUzi (entitetskaInspekcija : Zalba → Prop) : Norm Zalba Organ :=
  { zalbaDirektoru with
    scope := fun s => zalbaDirektoru.scope s ∧ (s.propis = .drzavni → entitetskaInspekcija s) }

/-- On that reading a decision under a BiH act without such a clause, as 63/08 in `witness`, is no collision. -/
theorem no_collision_uzi (e : Zalba → Prop) (s : Zalba) (hp : s.propis = .drzavni) (he : ¬ e s) :
    ¬ Collide zalbaMinistarstvu (zalbaDirektoruUzi e) s :=
  fun ⟨_, hb, _⟩ => he (hb.1.2 hp)

end BihLaw.Findings.Bih1188CrossCheck
