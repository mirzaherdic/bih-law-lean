import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0160: appeal on a right financed by the federal solidarity fund: second instance in the cantonal institute, whose decision is final (ZZO čl. 62 st. 1–2) vs second instance by the Federal Ministry of Health (Pravilnik čl. 41)

Zakon o zdravstvenom osiguranju (FBiH; Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18,
61/22; not an official consolidated text, the corpus's consolidation; čl. 62 and 63 are 1997 texts) and the
Federal Minister of Health's Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (31/02
with 20/19, which only inserts čl. 38a), adopted under ZZO čl. 35 st. 4 and čl. 122 (its preamble).
Formalized in MH-432.

ZZO čl. 62: 'Radi zaštite prava iz ovog zakona, osiguranim licima se u kantonalnom zavodu osiguranja osigurava
dvostepenost rješavanja u postupku koji je pokrenulo osigurano lice' (st. 1); 'Drugostepeno rješenje kantonalnog
zavoda osiguranja je konačno i protiv njega se može pokrenuti upravni spor pred nadležnim sudom' (st. 2). Čl. 63
applies the Zakon o upravnom postupku 'ako ovim zakonom nije drugačije uređeno'. The rights financed by the
federal solidarity fund are rights of the ZZO: the fund is formed under its čl. 13 and used under its čl. 82 for
the priority federal programmes and the most complex forms of care provided to insured persons.

The Pravilnik repeats čl. 62 st. 1 (its čl. 39) and then: 'Izuzetno od odredaba čl. 39. i 40. ovog pravilnika, o
pravima iz obaveznog zdravstvenog osiguranja koja se ostvaruju na teret sredstava federalnog fonda solidarnosti,
u drugom stepenu rješava Federalno ministarstvo zdravstva, u skladu sa odredbama člana 224. stav 4. Zakona o
upravnom postupku' (čl. 41). The Pravilnik's own procedure for such care: the chosen doctor's referral, the
opinion of the expert team, the consent of the authorised organ of the cantonal institute (čl. 25–28), and, where
consent is refused, 'na zahtjev osiguranog lica, direktor kantonalnog zavoda zdravstvenog osiguranja donosi
rješenje' (čl. 28 st. 3).

ZUP čl. 224 st. 4 (FBiH, 2/98, 48/99, 61/22, read in corpus/) sends appeals against first-instance decisions of
cantonal institutions 'donesenih na osnovu federalnih zakona' to the competent federal body. The ZZO is such a
law, but it regulates the second instance itself (čl. 62), and čl. 63 applies the ZUP only where the ZZO does not.
So the ZUP clause does not reach the ZZO's appeals, and the 'Izuzetno' of čl. 41 departs only from the Pravilnik's
own čl. 39–40, not from the law.

Modelling choices.
* Situation: an appeal against a first-instance decision of the cantonal institute on a right from compulsory
  health insurance: whether the insured person started the procedure, whether the right is exercised at the
  expense of the federal solidarity fund.
* Conduct: which body decides the appeal in second instance.
* No priority clause between the two: the law leaves the second instance to no bylaw; the Pravilnik's 'Izuzetno'
  names its own articles. Its reliance on ZUP čl. 224 st. 4 is a ground the law excludes (above), not a clause of
  the law yielding to it.
-/

namespace BihLaw.Findings.Bih0160

/-- An appeal by an insured person against a first-instance decision of the cantonal health insurance
institute. -/
structure Appeal where
  /-- The decision concerns a right from compulsory health insurance under the ZZO (ZZO čl. 62 st. 1 'prava iz
  ovog zakona'; Pravilnik čl. 41 'pravima iz obaveznog zdravstvenog osiguranja'). -/
  insuranceRight : Bool
  /-- The first-instance decision is the cantonal institute's (ZZO čl. 62; Pravilnik čl. 28 st. 3, 39). -/
  cantonalFirstInstance : Bool
  /-- The insured person started the procedure (ZZO čl. 62 st. 1; the request of Pravilnik čl. 28 st. 3). -/
  startedByInsured : Bool
  /-- The right is exercised at the expense of the federal solidarity fund (Pravilnik čl. 25, 41; ZZO čl. 13,
  82). -/
  solidarityFund : Bool
  deriving Repr

/-- The body that decides the appeal in second instance. -/
inductive SecondInstance where
  | cantonalInstitute
  | federalMinistry
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja",
    gazette := "Službene novine Federacije BiH 31/02, 20/19", article }

/-- ZZO čl. 62 st. 1–2: "Radi zaštite prava iz ovog zakona, osiguranim licima se u kantonalnom zavodu osiguranja
osigurava dvostepenost rješavanja u postupku koji je pokrenulo osigurano lice." "Drugostepeno rješenje kantonalnog
zavoda osiguranja je konačno i protiv njega se može pokrenuti upravni spor pred nadležnim sudom."

Conditions encoded: a right from this law, a procedure the insured person started, decided in first instance in
the cantonal institute. No exception for the solidarity fund. Compliant: the cantonal institute decides in second
instance. -/
def lawCantonal : Norm Appeal SecondInstance :=
  { source := zzoSource "čl. 62 st. 1, 2"
    scope := fun s => s.insuranceRight = true ∧ s.startedByInsured = true ∧ s.cantonalFirstInstance = true
    deontic := .duty fun _ b => b = .cantonalInstitute }

/-- Pravilnik čl. 41: "Izuzetno od odredaba čl. 39. i 40. ovog pravilnika, o pravima iz obaveznog zdravstvenog
osiguranja koja se ostvaruju na teret sredstava federalnog fonda solidarnosti, u drugom stepenu rješava Federalno
ministarstvo zdravstva, u skladu sa odredbama člana 224. stav 4. Zakona o upravnom postupku".

Conditions encoded: a right from compulsory health insurance exercised at the expense of the federal solidarity
fund, decided in first instance by the cantonal institute: the article departs from čl. 39–40, which give the
decision to the organs of the cantonal institute, only for the second instance, and ZUP čl. 224 st. 4, which it
applies, concerns first-instance decisions of cantonal institutions. Compliant: the Federal Ministry decides. -/
def pravilnikMinistry : Norm Appeal SecondInstance :=
  { source := pravilnikSource "čl. 41"
    scope := fun s => s.insuranceRight = true ∧ s.solidarityFund = true ∧ s.cantonalFirstInstance = true
    deontic := .duty fun _ b => b = .federalMinistry }

/-- Witness: an insured person referred for care financed by the federal solidarity fund is refused the consent
of the cantonal institute's authorised organ; at the person's request the institute's director issues a decision
giving the reasons (Pravilnik čl. 28 st. 3), and the person appeals. -/
def witness : Appeal :=
  { insuranceRight := true, cantonalFirstInstance := true, startedByInsured := true, solidarityFund := true }

theorem collide : Collide pravilnikMinistry lawCantonal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => SecondInstance.noConfusion (h1.symm.trans h2)⟩

/-- Rights not financed by the solidarity fund do not collide: the Pravilnik then repeats the law (čl. 39–40). -/
theorem no_collision_cantonal_right (s : Appeal) (h : s.solidarityFund = false) :
    ¬ Collide pravilnikMinistry lawCantonal s := by
  intro ⟨⟨⟨_, hs, _⟩, _⟩, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

/-- The witness in words: the cantonal institute's director refuses, by decision, care financed by the federal
solidarity fund, and the insured person appeals. ZZO čl. 62 has the appeal decided in the cantonal institute,
whose second-instance decision is final and open to an administrative dispute; Pravilnik čl. 41 has it decided by
the Federal Ministry of Health. One appeal cannot be decided in second instance by both. The Pravilnik is a bylaw
of the law; neither yields to the other (the ZZO's čl. 63 lets the ZUP, not a bylaw, apply where the ZZO is silent,
and it is not silent), and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict pravilnikMinistry lawCantonal :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the Pravilnik, wherever both govern. -/
theorem law_prevails (s : Appeal) (ha : lawCantonal.applies s) (hb : pravilnikMinistry.applies s) :
    Prevails lawCantonal pravilnikMinistry s :=
  (superior_beats_posterior (a := lawCantonal) (b := pravilnikMinistry) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0160
