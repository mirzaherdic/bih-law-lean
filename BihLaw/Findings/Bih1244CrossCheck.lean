import BihLaw.Defeasible

/-!
# BIH-1244, cross-check (MH-1260)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o prosvjetnoj inspekciji (Narodne novine Hercegbosanske županije
9/14, 10/26), čl. 1–10, 14–17, 23–31; Zakon o inspekcijama Federacije Bosne i Hercegovine (73/14, 19/17), čl. 1–16,
121–125, 136–139, 167–179; Zakon o upravnom postupku (2/98, 48/99, 61/22), čl. 1–4, 221–225, 230, 261–266; Okvirni
zakon o osnovnom i srednjem obrazovanju (18/03), čl. 56–59; Okvirni zakon o srednjem stručnom obrazovanju i obuci
(63/08), čl. 9, 21–24; Zakon o srednjem školstvu (12/04, 12/08), čl. 111. The cross-check modules of the sister findings
of other cantons (BIH-1149, BIH-1188) were read before writing.

**Claim.** The appeal against a Kanton 10 education inspector's decision made under a federal or BiH law goes to the
cantonal Ministry (cantonal čl. 28 st. 1) and to the director of the Federal Administration (federal čl. 137 st. 2).

## Readings

* *Cantonal čl. 28 st. 1* speaks of every decision of the inspector, whichever legislature's law it applies; čl. 4 st. 1
  gives supervision over 'zakona i drugih propisa' without distinction.
* *Federal čl. 6 st. 1 and čl. 168 st. 3* except inspections organised otherwise by special laws, and let a 'poseban
  zakon' regulate otherwise the *manner of exercising* an inspection placed in another body. `conflict` reads neither as
  reaching the appeal of čl. 137 st. 2, which names cantonal inspectors and has no proviso. If they do reach it
  and the special law may be cantonal, nothing collides (`no_collision_special`).
* *'Propisi BiH'* is read as every act of BiH. Čl. 6 st. 3, 18 tač. 2, 26, 49 st. 1 and 51 st. 2 speak only of those that
  leave inspection to the entity inspections. 63/08 does not (its čl. 23 st. 2 names 'nadležne obrazovne vlasti'). On the
  narrow reading the witness is outside čl. 137 st. 2 (`no_collision_narrow`).
* *A decision on a federal law.* Cantonal čl. 15 st. 1 tač. d has the inspector annul or declare void a school's
  administrative act 'ako su zato ispunjeni uvjeti iz Zakona o upravnom postupku'. The conditions are the ZUP's, the
  power is the cantonal law's. If that is a decision 'na osnovu federalnih zakona', ZUP čl. 224 st. 4 sends the appeal
  to a federal body, with no proviso and no 'propisi BiH' (`conflict_zup`). If its basis is the cantonal law that gives
  the power, čl. 224 st. 1 leaves the appeal to the canton.
* *State čl. 57 st. 2 (18/03)* itself sends a party dissatisfied with a decision on a report of a breach of that law's
  principles to the 'nadležno ministarstvo': an exception to both federal norms.
-/

namespace BihLaw.Findings.Bih1244CrossCheck

def zpi (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26", article }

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

/-- Whose act the decision is based on. -/
inductive Propis where
  | kantonalni
  | federalni
  | drzavni
  deriving DecidableEq, Repr

/-- An appeal against a first-instance decision made in inspection supervision. -/
structure Zalba where
  /-- The decision is a 'rješenje' of an education inspector of Kanton 10 (cantonal čl. 3, čl. 24 st. 2), an official
  of a cantonal administrative body. -/
  rjesenjeProsvjetnogInspektora : Bool
  /-- It concerns a matter of cantonal čl. 4 st. 1 in a supervised institution (čl. 7 st. 1). -/
  nadzorIzClana4 : Bool
  /-- The appellant is entitled and in time (cantonal čl. 28 st. 1 and 2; ZUP čl. 221 st. 1). -/
  dopustena : Bool
  propis : Propis
  /-- The BiH act applied leaves the inspection to the entity inspections (federal čl. 6 st. 3, čl. 51 st. 2). -/
  entitetskaInspekcija : Bool
  /-- The decision was given on a report of a breach of the principles of 18/03 (its čl. 57 st. 1). -/
  prijavaKrsenjaPrincipa : Bool

inductive Organ where
  | ministarstvoK10
  | direktorFederalneUprave
  | drugiFederalniOrgan
  | drugi
  deriving DecidableEq, Repr

/-- Cantonal čl. 28 st. 1: "Protiv rješenja se može se izjaviti žalba Ministarstvu znanosti, prosvjete, kulture i športa
u roku od 8 (slovima: osam) dana od dana zaprimanja rješenja."; st. 2: "Žalbu može izjaviti isključivo ravnatelj odnosno
zaposlenik kojemu je rješenjem izričito naređena radnja, zabranjen rad ili naložena obveza, te učenik, student ili drugi
polaznik ako je stranka u postupku. …" -/
def ministarstvu : Norm Zalba Organ :=
  { source := zpi "čl. 28 st. 1",
    scope := fun s => s.rjesenjeProsvjetnogInspektora = true ∧ s.nadzorIzClana4 = true ∧ s.dopustena = true,
    deontic := .duty fun _ o => o = .ministarstvoK10 }

/-- State čl. 57 st. 2: "… ako stranka ne bude zadovoljna rješenjem, ona može podnijeti pritužbu nadležnom ministarstvu,
koje je obavezno pritužbu riješiti u roku od 30 dana." -/
def prituzba : Exception Zalba :=
  { source := okvirni "čl. 57 st. 2", holds := fun s => s.prijavaKrsenjaPrincipa = true }

/-- Federal čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po federalnim ili
propisima BiH rješava direktor Federalne uprave." -/
def direktoru : Norm Zalba Organ :=
  { source := zi "čl. 137 st. 2",
    scope := fun s => s.rjesenjeProsvjetnogInspektora = true ∧ s.dopustena = true ∧ s.propis ≠ .kantonalni,
    exceptions := [prituzba],
    deontic := .duty fun _ o => o = .direktorFederalneUprave }

/-- ZUP čl. 224 st. 4: "O žalbi protiv prvostepenih rješenja kantonalnih organa uprave i kantonalnih ustanova donesenih
na osnovu federalnih zakona i drugih federalnih propisa rješavaju nadležni federalni organ uprave odnosno federalna
ustanova iz odgovarajuće upravne oblasti." Whichever federal body that is. -/
def federalnomOrganu : Norm Zalba Organ :=
  { source := zup "čl. 224 st. 4",
    scope := fun s => s.rjesenjeProsvjetnogInspektora = true ∧ s.dopustena = true ∧ s.propis = .federalni,
    exceptions := [prituzba],
    deontic := .duty fun _ o => o = .direktorFederalneUprave ∨ o = .drugiFederalniOrgan }

/-- The inspector orders a vocational school to cut the part of the curriculum it wrote itself to the 30 % of 63/08
čl. 9 st. 2: "Dio nastavnog plana i programa koji se izrađuje u školama ne sadrži više od 30% sveukupnog nastavnog plana
i programa." The school's head, whom the order binds, appeals in time. -/
def witness : Zalba :=
  { rjesenjeProsvjetnogInspektora := true, nadzorIzClana4 := true, dopustena := true, propis := .drzavni,
    entitetskaInspekcija := false, prijavaKrsenjaPrincipa := false }

/-- In `witness` the decision is the education inspector's, on how a school works, so the Ministry decides the appeal;
it is made under a law of BiH, so the director of the Federal Administration does. One body cannot be both. The two
norms are of different legal orders and neither yields. Rests on the wide reading of 'propisi BiH' and on čl. 6 and 168
not reaching appeals. -/
theorem conflict : GenuineConflict ministarstvu direktoru := by
  refine ⟨witness, ⟨⟨by simp [ministarstvu, witness], by simp [ministarstvu]⟩,
    ⟨by simp [direktoru, witness], by simp [direktoru, prituzba, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [ministarstvu, direktoru, zpi, zi]) (fun h => h) (fun h => h)⟩
  intro o ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- The inspector annuls a school's administrative act because the conditions of the ZUP are met (cantonal čl. 15 st. 1
tač. d), taken as a decision on the basis of that federal law. ZUP čl. 224 st. 4 then collides with čl. 28 st. 1. -/
theorem conflict_zup : GenuineConflict ministarstvu federalnomOrganu := by
  refine ⟨{ witness with propis := .federalni }, ⟨⟨by simp [ministarstvu, witness], by simp [ministarstvu]⟩,
    ⟨by simp [federalnomOrganu, witness], by simp [federalnomOrganu, prituzba, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [ministarstvu, federalnomOrganu, zpi, zup]) (fun h => h) (fun h => h)⟩
  intro o ⟨h1, h2⟩
  rw [h1] at h2
  rcases h2 with h | h <;> cases h

/-- A decision under a cantonal law collides with neither federal norm. -/
theorem no_collision_cantonal (s : Zalba) (h : s.propis = .kantonalni) :
    ¬ Collide ministarstvu direktoru s ∧ ¬ Collide ministarstvu federalnomOrganu s := by
  constructor
  · intro ⟨_, hb, _⟩
    exact hb.1.2.2 h
  · intro ⟨_, hb, _⟩
    have hf := hb.1.2.2
    rw [h] at hf
    cases hf

/-- Čl. 137 st. 2 with 'propisi BiH' read as only those leaving inspection to the entity inspections. -/
def direktoruUsko : Norm Zalba Organ :=
  { direktoru with
    scope := fun s => direktoru.scope s ∧ (s.propis = .drzavni → s.entitetskaInspekcija = true) }

/-- On the narrow reading `witness` is no collision. -/
theorem no_collision_narrow : ¬ Collide ministarstvu direktoruUsko witness := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2 rfl
  cases h

/-- Čl. 137 st. 2 if čl. 6 st. 1 or 168 st. 3 excepts an inspection that a cantonal law organises in a ministry. -/
def direktoruOsimPosebnih : Norm Zalba Organ :=
  { direktoru with
    exceptions := [prituzba,
      { source := zi "čl. 6 st. 1; čl. 168 st. 3", holds := fun s => s.rjesenjeProsvjetnogInspektora = true }] }

/-- On that reading no decision of the education inspector collides. -/
theorem no_collision_special (s : Zalba) : ¬ Collide ministarstvu direktoruOsimPosebnih s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) ha.1.1

end BihLaw.Findings.Bih1244CrossCheck
