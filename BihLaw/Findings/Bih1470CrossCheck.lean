import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1470, cross-check (MH-1352)

Second formalization, written without reading `BihLaw.Findings.Bih1470` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1352 and the texts in `corpus/`.

**The texts**

* K10 Zakon o radu (10/22, in force 21. 9. 2022) čl. 20 st. 4: "U zavodima, agencijama, direkcijama i upravnim organizacijama
  pod drugim nazivom, pravnim osobama s javnim ovlastima na području Hercegbosanske županije, kao i u javnim ustanovama i
  javnim poduzećima čiji je osnivač Županija, grad ili općina, te u gospodarskim društvima u kojima Županija, grad ili općina
  sudjeluje sa više od 50% ukupnog kapitala, prijem u radni odnos vrši se nakon provedene procedure obveznog javnog
  oglašavanja za prijem u radni odnos." St. 5 leaves the Government to prescribe the 'postupak prijema u radni odnos iz
  stavka (4)'. Čl. 1: the law governs 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'.
* FBiH Zakon o radu čl. 20a st. 2: the same rule for the whole Federation, founders 'Federacija, kanton, grad ili općina'.
* K10 Uredba 4/23 (in force 20. 4. 2023) čl. 5: "Iznimno od odredbe članka 4. ove Uredbe, kod poslodavaca iz članka 1.
  stavak (1) ove Uredbe prijem u radni odnos vrši se bez provedene procedure obveznog javnog oglašavanja u slučaju: …" b, c, d.

**Readings**

* St. 5 delegates the procedure of the admission 'iz stavka (4)', which is the admission after a notice; it does not
  allow the Government to say when no notice is needed. The law makes no difference by the length of the contract.
* 'Drugim zakonom' (čl. 1) is a law; a Government decree is none. Where another law does regulate the admission otherwise,
  the laws' norms have an exception (`drugimZakonomDrukcije`).
* Čl. 5 is read as leave to admit without a notice. Read as an order to do so, it would collide all the more.
* The programmes of tač. c run under the FBiH Zakon o posredovanju u zapošljavanju; no provision on public notices was found
  there, nor in the FBiH law on infectious diseases.
-/

namespace BihLaw.Findings.Bih1470CrossCheck

open BihLaw

/-- The employers the three provisions list, and those outside them. -/
inductive Poslodavac where
  /-- 'zavodi, agencije, direkcije i upravne organizacije pod drugim nazivom' of the canton -/
  | zavodIliUpravnaOrganizacija
  /-- 'pravne osobe sa javnim ovlastima prenesenim županijskim propisima' (Uredba čl. 1 st. 1) -/
  | javneOvlastiZupanijskimPropisom
  /-- public powers in the canton, given by another regulation: in the laws' list, not in the decree's -/
  | javneOvlastiDrugimPropisom
  /-- founded by the canton, a city or a municipality -/
  | javnaUstanovaIliPoduzece
  /-- a company; the public share of the capital in percent -/
  | gospodarskoDrustvo (udio : Nat)
  /-- anybody else -/
  | drugi
  deriving Repr, DecidableEq

/-- An admission to employment at an employer in Kanton 10. -/
structure Situation where
  poslodavac : Poslodavac
  /-- 'postupak prijema … reguliran posebnim propisom', state-service bodies and schools included (Uredba čl. 1 st. 1, 2) -/
  posebanPropis : Bool
  /-- another law or a treaty regulates the admission otherwise (čl. 1 of both laws) -/
  drugimZakonomDrukcije : Bool
  /-- the fixed term in months; `none`: indefinite duration -/
  trajanje : Option Nat
  /-- somebody was already admitted under tač. b to the same post in the calendar year -/
  vecKoristenoUGodini : Bool
  /-- under a programme of the public employment services, run under the FBiH Zakon o posredovanju -/
  programZaposljavanja : Bool
  /-- a disaster or epidemic declared in the canton, or a state of emergency declared in FBiH -/
  proglasenoStanje : Bool
  /-- all months of such employment on the post, this contract included -/
  ukupnoMjeseci : Nat
  deriving Repr, DecidableEq

/-- How the admission is made. -/
inductive Prijem where
  | nakonJavnogOglasa
  | bezJavnogOglasa
  deriving Repr, DecidableEq

/-- The employers of the laws' lists. -/
def javniSektor : Poslodavac → Prop
  | .gospodarskoDrustvo u => 50 < u
  | .drugi => False
  | _ => True

/-- The employers of Uredba čl. 1 st. 1. -/
def poslodavacIzUredbe : Poslodavac → Prop
  | .gospodarskoDrustvo u => 50 < u
  | .drugi => False
  | .javneOvlastiDrugimPropisom => False
  | _ => True

/-- Tač. b: 'na određeno vrijeme najdulje do šest (6) mjeseci, jednokratno u tijeku jedne kalendarske godine za konkretno
radno mjesto'. -/
def tackaB (s : Situation) : Prop :=
  (∃ m, s.trajanje = some m ∧ m ≤ 6) ∧ s.vecKoristenoUGodini = false

/-- Tač. c: 'na određeno vrijeme po programima zapošljavanja javnih službi za upošljavanje'. -/
def tackaC (s : Situation) : Prop :=
  (∃ m, s.trajanje = some m) ∧ s.programZaposljavanja = true

/-- Tač. d: 'na određeno vrijeme najdalje do dvanaest (12) mjeseci ukupno za konkretno radno mjesto, za vrijeme proglašenog
stanja prirodne ili druge nesreće ili epidemije …'. -/
def tackaD (s : Situation) : Prop :=
  (∃ m, s.trajanje = some m ∧ m ≤ s.ukupnoMjeseci) ∧ s.ukupnoMjeseci ≤ 12 ∧ s.proglasenoStanje = true

/-- Uredba čl. 5 with the conditions `slucaj` of one of its points: the admission may be made without a notice. -/
def uredba5 (clanak : String) (slucaj : Situation → Prop) : Norm Situation Prijem where
  source :=
    { jurisdiction := .canton "10", rank := .bylaw
      act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji"
      gazette := "Narodne novine Hercegbosanske županije 4/23", article := clanak }
  enacted := 20230420
  scope s := poslodavacIzUredbe s.poslodavac ∧ slucaj s
  exceptions :=
    [{ source :=
        { jurisdiction := .canton "10", rank := .bylaw
          act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji"
          gazette := "Narodne novine Hercegbosanske županije 4/23", article := "čl. 1 st. 1 i 2" }
       holds := fun s => s.posebanPropis = true }]
  deontic := .permission fun _ c => c = .bezJavnogOglasa

/-- The rule of both labour laws: at the employers listed, admission only after the mandatory public notice, unless
another law provides otherwise (čl. 1, which gives way to laws only). -/
def zakon (izvor clan1 : Source) (stupio : Nat) : Norm Situation Prijem where
  source := izvor
  enacted := stupio
  scope s := javniSektor s.poslodavac
  exceptions := [{ source := clan1, holds := fun s => s.drugimZakonomDrukcije = true }]
  yields src := src.rank = .law ∧ src.act ≠ "Zakon o radu"
  deontic := .duty fun _ c => c = .nakonJavnogOglasa

def izvorK10 (clanak : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := clanak }

def izvorFBiH (clanak : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := clanak }

/-- K10 Zakon o radu čl. 20 st. 4. -/
def zakonK10 : Norm Situation Prijem := zakon (izvorK10 "čl. 20 st. 4") (izvorK10 "čl. 1") 20220921

/-- FBiH Zakon o radu čl. 20a st. 2 (the day of entry into force plays no part between legal orders and is not given). -/
def zakonFBiH : Norm Situation Prijem := zakon (izvorFBiH "čl. 20a st. 2") (izvorFBiH "čl. 1") 0

/-- In any case of čl. 5 not regulated by a special regulation or another law, the decree and either law collide, and
nothing settles it: the decree is a bylaw, and the laws give way only to laws. -/
theorem sukob {clanak : String} {slucaj : Situation → Prop} {izvor clan1 : Source} {d : Nat} (hl : izvor.rank = .law)
    (s : Situation) (hp : poslodavacIzUredbe s.poslodavac) (hs : slucaj s)
    (h1 : s.posebanPropis = false) (h2 : s.drugimZakonomDrukcije = false) :
    GenuineConflictAt (uredba5 clanak slucaj) (zakon izvor clan1 d) s := by
  refine ⟨⟨⟨⟨hp, hs⟩, ?_⟩, ⟨?_, ?_⟩, .bezJavnogOglasa, rfl, ?_⟩, unsettled_of_rank_ne ?_ ?_ ?_⟩
  · intro e he
    simp only [uredba5, List.mem_singleton] at he
    subst he
    simp [h1]
  · show javniSektor s.poslodavac
    revert hp
    cases s.poslodavac <;> simp [poslodavacIzUredbe, javniSektor]
  · intro e he
    simp only [zakon, List.mem_singleton] at he
    subst he
    simp [h2]
  · intro h
    cases h
  · show Rank.bylaw ≠ izvor.rank
    rw [hl]; decide
  · exact id
  · intro h
    exact Rank.noConfusion h.1

/-- A cantonal public institution admits a worker for six months, for the first time that year on the post. -/
def naSestMjeseci : Situation :=
  { poslodavac := .javnaUstanovaIliPoduzece, posebanPropis := false, drugimZakonomDrukcije := false
    trajanje := some 6, vecKoristenoUGodini := false, programZaposljavanja := false, proglasenoStanje := false
    ukupnoMjeseci := 6 }

/-- The same institution admits a worker for a year under a programme of the employment service. -/
def poProgramu : Situation := { naSestMjeseci with trajanje := some 12, programZaposljavanja := true, ukupnoMjeseci := 12 }

/-- The same institution admits a worker for a year during a declared epidemic. -/
def uEpidemiji : Situation := { naSestMjeseci with trajanje := some 12, proglasenoStanje := true, ukupnoMjeseci := 12 }

/-- **Tač. b against the cantonal law.** Witness: a cantonal public institution that admits a worker for six months, once in
the year, with no special regulation. The decree lets it do so without a notice; čl. 20 st. 4 of the law under which the
decree was made asks for the notice at every admission of such an employer. -/
theorem conflict : GenuineConflict (uredba5 "čl. 5 tač. b" tackaB) zakonK10 :=
  ⟨naSestMjeseci, sukob rfl _ trivial ⟨⟨6, rfl, by decide⟩, rfl⟩ rfl rfl⟩

/-- Tač. c, the employment programmes, against the cantonal law. -/
theorem conflict_c : GenuineConflict (uredba5 "čl. 5 tač. c" tackaC) zakonK10 :=
  ⟨poProgramu, sukob rfl _ trivial ⟨⟨12, rfl⟩, rfl⟩ rfl rfl⟩

/-- Tač. d, a declared disaster or epidemic, against the cantonal law. -/
theorem conflict_d : GenuineConflict (uredba5 "čl. 5 tač. d" tackaD) zakonK10 :=
  ⟨uEpidemiji, sukob rfl _ trivial ⟨⟨12, rfl, by decide⟩, by decide, rfl⟩ rfl rfl⟩

/-- All three points against the federal law, which binds the canton's employers by name. -/
theorem conflict_fbih :
    GenuineConflict (uredba5 "čl. 5 tač. b" tackaB) zakonFBiH ∧
    GenuineConflict (uredba5 "čl. 5 tač. c" tackaC) zakonFBiH ∧
    GenuineConflict (uredba5 "čl. 5 tač. d" tackaD) zakonFBiH :=
  ⟨⟨naSestMjeseci, sukob rfl _ trivial ⟨⟨6, rfl, by decide⟩, rfl⟩ rfl rfl⟩,
   ⟨poProgramu, sukob rfl _ trivial ⟨⟨12, rfl⟩, rfl⟩ rfl rfl⟩,
   ⟨uEpidemiji, sukob rfl _ trivial ⟨⟨12, rfl, by decide⟩, by decide, rfl⟩ rfl rfl⟩⟩

/-- Control: where another law regulates the admission otherwise, čl. 20 st. 4 does not govern and nothing collides. -/
theorem drugi_zakon_nema_sukoba (n : Norm Situation Prijem) (s : Situation) (h : s.drugimZakonomDrukcije = true) :
    ¬ GenuineConflictAt n zakonK10 s :=
  not_genuine_of_defeated (.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

end BihLaw.Findings.Bih1470CrossCheck
