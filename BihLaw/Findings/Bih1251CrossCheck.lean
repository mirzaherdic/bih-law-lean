import BihLaw.Defeasible

/-!
# BIH-1251, cross-check (MH-1261)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o obrazovanju odraslih (Narodne novine Hercegbosanske županije 1/17),
čl. 1–24, 32–37, 39–43; Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH
63/08), čl. 1–9, 21–25.

**Claim.** In Kanton 10 the programme of adult education of a secondary vocational school is adopted by the school, with
the Ministry's prior consent; under the state framework law the competent minister adopts it.

## Readings

* *One document.* The cantonal 'program' fixes the subjects and contents, the duration in hours, the forms of teaching,
  and the staff, teaching and space conditions (čl. 14). The state 'nastavni plan i program' fixes the same (čl. 8 st. 4).
  Čl. 21 st. 1 of the state law has the one 'za obrazovanje i obuku odraslih' adopted by the minister.
* *Consent is not adoption.* The state law keeps the two apart in one paragraph: the authorities give 'saglasnost' to the
  organizing of the training, and the minister 'donosi' the curriculum. The cantonal law has the organizer adopt ('donosi')
  and the Ministry consent. A programme has one adopter.
* *The part designed in schools* (state čl. 8 st. 1, čl. 9 st. 2 and 3: up to 30 percent, settled by the teachers'
  council and approved by the minister) is a part of a curriculum the minister adopts, so it does not make the school the
  adopter of the whole.
* *Which schools and programmes.* The state law covers secondary vocational schools (čl. 2 tač. b), and training of adults
  within their registered activity and with the authorities' consent. Primary education and higher education programmes for
  adults are outside it, though čl. 10 of the cantonal law covers them.
-/

namespace BihLaw.Findings.Bih1251CrossCheck

def zoo (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Hercegbosanske županije 1/17", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

/-- Programmes of cantonal čl. 10: the first seven are the formal ones (st. 2 tač. a to g), the last two stand for the
non-formal ones (st. 3). -/
inductive Vrsta where
  | osnovnoObrazovanje
  | srednjaStrucnaSprema
  | visokoskolski
  | prvoZanimanje
  | prekvalifikacija
  | dokvalifikacija
  | osposobljavanjeManjeSlozeni
  /-- St. 3 tač. a and b: training and advanced training. -/
  | osposobljavanjeIliUsavrsavanje
  /-- St. 3 tač. c to j. -/
  | drugiNeformalni
  deriving DecidableEq, Repr

/-- Cantonal čl. 10 st. 2. -/
def Vrsta.formalni : Vrsta → Bool
  | .osposobljavanjeIliUsavrsavanje | .drugiNeformalni => false
  | _ => true

/-- Within secondary vocational education and training of state čl. 2 tač. a ('osposobljavanja i usavršavanja … a obuhvata
i stručnu obuku djece i odraslih') and čl. 4 st. 3 ('dokvalifikaciju, prekvalifikaciju'). -/
def Vrsta.strucna : Vrsta → Bool
  | .srednjaStrucnaSprema | .prvoZanimanje | .prekvalifikacija | .dokvalifikacija | .osposobljavanjeManjeSlozeni
  | .osposobljavanjeIliUsavrsavanje => true
  | _ => false

/-- A programme of adult education that an organizer in Kanton 10 is to carry out. -/
structure Program where
  /-- The organizer may carry out adult education under cantonal čl. 9 and 18 (registered, conditions met). -/
  organizatorK10 : Bool
  /-- The organizer is a secondary vocational school (state čl. 2 tač. b). -/
  srednjaStrucnaSkola : Bool
  /-- The training is within the school's registered activity (state čl. 21 st. 1). -/
  uRegistriranojDjelatnosti : Bool
  /-- The competent education authorities consented to the training being organized (state čl. 21 st. 1). -/
  saglasnostZaObuku : Bool
  vrsta : Vrsta
  /-- Introduced as a pilot programme ('ogledni program', cantonal čl. 11). -/
  ogledni : Bool

inductive Donosilac where
  | organizator
  | ministar
  | drugi
  deriving DecidableEq, Repr

/-- Conduct: who adopts the programme, and whether the Ministry consented beforehand. -/
structure Donosenje where
  donosi : Donosilac
  prethodnaSuglasnost : Bool

def organizatorUzSuglasnost (d : Donosenje) : Prop := d.donosi = .organizator ∧ d.prethodnaSuglasnost = true

/-- Cantonal čl. 11: pilot programmes are introduced on the proposal of the organizer, a chamber or others, with the
Ministry's consent; the article has its own procedure. -/
def ogledniProgrami : Exception Program :=
  { source := zoo "čl. 11", holds := fun s => s.ogledni = true }

/-- Cantonal čl. 10 st. 5 (as printed): "Programe iz stavka (2) ovoga članka, donosiorganizator za obrazovanje odraslih uz
prethodnu suglasnost Ministarstva." -/
def formalniDonosiOrganizator : Norm Program Donosenje :=
  { source := zoo "čl. 10 st. 5", enacted := 20170208,
    scope := fun s => s.organizatorK10 = true ∧ s.vrsta.formalni = true,
    exceptions := [ogledniProgrami],
    deontic := .duty fun _ d => organizatorUzSuglasnost d }

/-- Cantonal čl. 10 st. 6: "Programe iz stavka (3) ovog članka donosi organizator obrazovanja uz prethodnu suglasnost
Ministarstva." -/
def neformalniDonosiOrganizator : Norm Program Donosenje :=
  { source := zoo "čl. 10 st. 6", enacted := 20170208,
    scope := fun s => s.organizatorK10 = true ∧ s.vrsta.formalni = false,
    exceptions := [ogledniProgrami],
    deontic := .duty fun _ d => organizatorUzSuglasnost d }

/-- State čl. 21 st. 1: "Škole mogu organizirati obuku odraslih u okviru svojih registriranih djelatnosti, uz saglasnost
nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku odraslih." The
cantons had to bring their laws into line within six months (čl. 24). -/
def donosiMinistar : Norm Program Donosenje :=
  { source := okvirni "čl. 21 st. 1", enacted := 20080813,
    scope := fun s => s.srednjaStrucnaSkola = true ∧ s.uRegistriranojDjelatnosti = true ∧ s.saglasnostZaObuku = true ∧
      s.vrsta.strucna = true,
    deontic := .duty fun _ d => d.donosi = .ministar }

/-- A retraining programme of a secondary vocational school in Kanton 10, within its registered activity and with the
authorities' consent to the training; not a pilot. -/
def witness : Program :=
  { organizatorK10 := true, srednjaStrucnaSkola := true, uRegistriranojDjelatnosti := true, saglasnostZaObuku := true,
    vrsta := .prekvalifikacija, ogledni := false }

/-- The same school's non-formal training programme. -/
def witnessNeformalni : Program := { witness with vrsta := .osposobljavanjeIliUsavrsavanje }

/-- No programme is adopted both by the organizer and by the minister. -/
theorem jedan_donosilac (d : Donosenje) : ¬ (organizatorUzSuglasnost d ∧ d.donosi = .ministar) := by
  rintro ⟨⟨h, _⟩, h'⟩
  rw [h] at h'
  cases h'

theorem unsettled : ¬ Settled formalniDonosiOrganizator donosiMinistar ∧
    ¬ Settled donosiMinistar formalniDonosiOrganizator :=
  unsettled_of_order_ne (by simp [formalniDonosiOrganizator, donosiMinistar, zoo, okvirni]) (fun h => h) (fun h => h)

/-- In `witness` the programme is a formal one of čl. 10 st. 2 tač. e, which the school must adopt itself with the Ministry's
consent, and a curriculum for the training of adults in a secondary vocational school, which the minister must adopt. -/
theorem conflict : GenuineConflict formalniDonosiOrganizator donosiMinistar := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, fun d => jedan_donosilac d⟩, unsettled⟩
  · simp [formalniDonosiOrganizator, witness, Vrsta.formalni]
  · simp [formalniDonosiOrganizator, ogledniProgrami, witness]
  · simp [donosiMinistar, witness, Vrsta.strucna]
  · simp [donosiMinistar]

/-- The same for the non-formal training programmes of čl. 10 st. 6. -/
theorem conflict_neformalni : GenuineConflict neformalniDonosiOrganizator donosiMinistar := by
  refine ⟨witnessNeformalni, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, fun d => jedan_donosilac d⟩,
    unsettled_of_order_ne (by simp [neformalniDonosiOrganizator, donosiMinistar, zoo, okvirni]) (fun h => h)
      (fun h => h)⟩
  · simp [neformalniDonosiOrganizator, witnessNeformalni, witness, Vrsta.formalni]
  · simp [neformalniDonosiOrganizator, ogledniProgrami, witnessNeformalni, witness]
  · simp [donosiMinistar, witnessNeformalni, witness, Vrsta.strucna]
  · simp [donosiMinistar]

end BihLaw.Findings.Bih1251CrossCheck
