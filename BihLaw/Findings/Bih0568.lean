import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0568: an under-reporting error found more than 180 days after the profit tax return: file an amended return within 15 days (Zakon o Poreznoj upravi FBiH čl. 22 st. 4) vs only notify the office, no self-filed amendment (Zakon o porezu na dobit čl. 50 st. 1 and 2)

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (ZPU; Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; consolidated in `corpus/` from the published texts). Its paragraphs are not numbered
and are cited by position. Čl. 22 st. 1 to 4 are the 33/02 text (40/10 added st. 5, on the Tax Administration's own amendments, which 27/12
reworded); čl. 2 st. 1 is the 33/02
sentence as 27/12 and 44/22 changed it (44/22 čl. 1, read on the Tax Administration's copy of the amending act: 'u
članu 2. stav (1) iza riječi "organima," dodaju se riječi: "prava i obaveze zaposlenika Porezne uprave,"'; it touches
nothing else of čl. 2). 33/02 was published on 19 July 2002 (gazette act list, `scripts/corpus/gazette_toc.py`) and
entered into force on the eighth day after (čl. 99): 27 July 2002.

Zakon o porezu na dobit (ZPD; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 50 is the 15/16 text). 15/16 was published on
26 February 2016 (gazette act list) and entered into force on the eighth day after (čl. 62): 5 March 2016.

ZPU čl. 22 st. 4 (fourth paragraph): 'Porezni obveznik koji otkrije da je napravljena greška ili propust na poreznoj
prijavi koju je ranije podnio ili ju je podnio neko u njegovo ime, a koja je dovela do manje prijavljene porezne obaveze,
podnosi izmijenjenu poreznu prijavu u kojoj je izvršena ispravka greške ili propusta u roku od petnaest (15) dana od
otkrivanja greške ili propusta.' St. 1: 'Porezni obveznik može izmijeniti prethodno podnesenu poreznu prijavu.'
ZPU čl. 1 st. 2: the law applies to 'svih vrsta federalnih, kantonalnih, gradskih i općinskih poreza'; profit tax is a
federal tax (ZPD čl. 1 st. 1).
ZPU čl. 2 st. 1: 'Ukoliko su odredbe ovog zakona kojima se reguliraju … podnošenje poreznih prijava i plaćanje poreza
… drugačije uređene drugim zakonima u Federaciji, tada će odredbe ovog zakona imati prioritet nad drugim odredbama u
navedenim oblastima.' St. 2 excepts three named laws and one decision; the profit tax law is not among them.
ZPD čl. 50 st. 1: 'Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u roku 180
dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi koja je
prethodno podnesena.' St. 2: 'Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene
porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave.'

Priority, as `BihLaw/Defeasible.lean` reads it.
* *Express*: ZPU čl. 2 st. 1 gives its provisions on 'podnošenje poreznih prijava' priority over other laws of the
  Federation that regulate them differently: `overrides` (same legal order and rank), every FBiH law but the ZPU itself
  and the laws st. 2 names. It points to the ZPU.
* *Posterior*: the ZPD (in force 5 March 2016) is later than the ZPU (27 July 2002). Provisions of one act share its
  date once consolidated, so čl. 2 as amended by 44/22 keeps 2002 (44/22 added only the words on the employees' rights
  and duties). It points to the ZPD.
* *Specialis*: the conditions cross, so it points to neither: the ZPU covers every tax (a return of another tax is under
  čl. 22 st. 4 and not under ZPD čl. 50), the ZPD every correction of the profit tax return (an over-reported liability
  is under ZPD čl. 50 and not under ZPU čl. 22 st. 4). Restricted to profit tax, ZPU st. 4 would even be the narrower
  norm. Were the ZPD taken to be special for being the profit tax's own law, specialis would point where posterior does
  and nothing below would change.
* The rules point opposite ways (express against posterior), so neither norm is settled over the other and the collision
  is genuine (`unsettled`). Whether an express priority clause of an earlier framework law prevails over a later special
  law that does not mention it is the question the text leaves open; the model does not decide it.

Readings the proof rests on.
* ZPD čl. 50 st. 1 and 2 read together (`Reading.exclusive`): within 180 days of the first return the taxpayer may file
  an amended return itself; after them it notifies the office and does not file one itself ('sam' in st. 1; st. 2 says
  what it does then). This is the reading BIH-0468 rests on. On the other reading (`Reading.noticeAlso`: st. 2 adds a
  duty to notify and forbids nothing) the taxpayer can notify and file, and the two laws collide nowhere
  (`no_collision_on_noticeAlso`).
* A 'greška ili propust' on the return (ZPU) is a case of 'ispravljanje greške ili dopune podataka' (ZPD): correcting
  an omission supplements the data.
* Days: the ZPD's 180 days run from the day the first return was filed; the witness discovers the error 200 days after
  it, so how the first day is counted and whether a last day on a non-working day moves (ZPU čl. 3 tač. (11)) does not
  matter for it (`shift` covers the move, up to any number of days below 20 in `collide_of_late`).

Modelling choices.
* Situation: a taxpayer that filed a return itself and later discovers an error or omission on it: whether it is a
  profit tax return (ZPD čl. 49), whether the error led to an under-reported liability, the days from filing the first
  return to the discovery, and the days by which the ZPD's last day moves to a working day. Conduct: `none` (no amended
  return filed after the discovery) or `some k` (an amended return filed by the taxpayer itself `k` days after the
  discovery).
-/

namespace BihLaw.Findings.Bih0568

/-- How ZPD čl. 50 st. 2 relates to st. 1. -/
inductive Reading where
  /-- St. 1 and 2 together: after the 180 days only a notice, no self-filed amended return. -/
  | exclusive
  /-- St. 2 adds a duty to notify and forbids nothing. -/
  | noticeAlso
  deriving Repr, DecidableEq

/-- A taxpayer that discovers an error or omission on a return it filed earlier. -/
structure Discovery where
  /-- The return is the profit tax return of ZPD čl. 49 (otherwise a return of another tax under the ZPU). -/
  profitTax : Bool
  /-- There is an error or omission on the return ('greška ili propust'; ZPD 'ispravljanja greške ili dopune podataka'). -/
  errorOrOmission : Bool
  /-- The error or omission led to an under-reported tax liability ('dovela do manje prijavljene porezne obaveze'). -/
  underReported : Bool
  /-- Days from filing the first return to discovering the error. -/
  discoveredAfter : Nat
  /-- Days by which the last of the ZPD's 180 days moves to a working day. -/
  shift : Nat
  deriving Repr

/-- `none`: no amended return after the discovery; `some k`: the taxpayer itself files one `k` days after it. -/
abbrev Filing := Option Nat

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

def zpdAct : String := "Zakon o porezu na dobit"

/-- The acts ZPU čl. 2 st. 2 takes out of the priority of st. 1. -/
def exceptedActs : List String :=
  ["Zakon o naplati i djelimičnom otpisu dugovanja sportskim kolektivima",
   "Zakon o visini stope zatezne kamate na javne prihode",
   "Zakon o finansijskoj konsolidaciji privrednih društava u Federaciji Bosne i Hercegovine",
   "Odluka o uslovima raspolaganja obveznicama Federacije Bosne i Hercegovine na osnovu ratnih potraživanja pravnih lica"]

def zpuSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := zpuAct,
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

def zpdSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := zpdAct,
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

/-- ZPU čl. 22 st. 4: "Porezni obveznik koji otkrije da je napravljena greška ili propust na poreznoj prijavi koju je
ranije podnio …, a koja je dovela do manje prijavljene porezne obaveze, podnosi izmijenjenu poreznu prijavu u kojoj je
izvršena ispravka greške ili propusta u roku od petnaest (15) dana od otkrivanja greške ili propusta."

Conditions encoded: an error or omission on the earlier return that led to an under-reported liability, discovered
(any tax: čl. 1 st. 2). Compliant: an amended return filed within 15 days of the discovery.
Priority: čl. 2 st. 1 ("… podnošenje poreznih prijava … drugačije uređene drugim zakonima u Federaciji, tada će odredbe
ovog zakona imati prioritet nad drugim odredbama u navedenim oblastima"), with the exceptions of st. 2: `overrides`
every other FBiH law not named in st. 2. In force 27 July 2002 (33/02, čl. 99). -/
def fileWithin15Days : Norm Discovery Filing :=
  { source := zpuSrc "čl. 22 st. 4"
    enacted := 20020727
    scope := fun s => s.errorOrOmission = true ∧ s.underReported = true
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ zpuAct ∧ src.act ∉ exceptedActs
    deontic := .duty fun _ c => ∃ k, c = some k ∧ k ≤ 15 }

/-- ZPD čl. 50 st. 1 and 2: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u
roku 180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi koja
je prethodno podnesena." / "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene
porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave."

Conditions encoded: the profit tax return of čl. 49, an error to correct or data to supplement. Compliant on
`Reading.exclusive`: no amended return filed by the taxpayer itself after the 180th day from the first return (moved to a
working day); on `Reading.noticeAlso`: anything (st. 2 forbids nothing). No clause on priority. In force 5 March 2016
(15/16, čl. 62). -/
def notAfter180Days (r : Reading) : Norm Discovery Filing :=
  { source := zpdSrc "čl. 50 st. 1 and 2"
    enacted := 20160305
    scope := fun s => s.profitTax = true ∧ s.errorOrOmission = true
    deontic := .duty fun s c => r = .noticeAlso ∨ ∀ k, c = some k → s.discoveredAfter + k ≤ 180 + s.shift }

/-- Witness: a profit taxpayer finds, 200 days after filing its return, an error that under-reported its tax. -/
def witness : Discovery :=
  { profitTax := true, errorOrOmission := true, underReported := true, discoveredAfter := 200, shift := 0 }

/-- Any discovery of an under-reporting error on the profit tax return after the 180 days (and any move of the last day)
collides on `Reading.exclusive`: the ZPU requires an amended return within 15 days, the ZPD allows none. -/
theorem collide_of_late (s : Discovery) (hp : s.profitTax = true) (he : s.errorOrOmission = true)
    (hu : s.underReported = true) (hl : 180 + s.shift < s.discoveredAfter) :
    Collide fileWithin15Days (notAfter180Days .exclusive) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨he, hu⟩, Norm.applies_of_no_exceptions rfl ⟨hp, he⟩, ?_⟩
  intro c ⟨⟨k, hc, _⟩, hd⟩
  rcases hd with h | h
  · exact Reading.noConfusion h
  · have := h k hc
    omega

theorem collide : Collide fileWithin15Days (notAfter180Days .exclusive) witness :=
  collide_of_late witness rfl rfl rfl (by decide)

/-- Express priority points to the ZPU (čl. 2 st. 1 overrides the ZPD, a law of the Federation not named in st. 2). -/
theorem express_zpu : PrevailsBy .express fileWithin15Days (notAfter180Days r) := by
  refine Or.inr ⟨⟨rfl, rfl, ?_, ?_⟩, rfl, rfl⟩
  · show zpdAct ≠ zpuAct
    decide
  · show zpdAct ∉ exceptedActs
    decide

/-- *Lex posterior* points to the ZPD (2016 against 2002). -/
theorem posterior_zpd : PrevailsBy .posterior (notAfter180Days r) fileWithin15Days := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · show zpdAct ≠ zpuAct
    decide
  · show 0 < 20020727
    decide
  · show 20020727 < 20160305
    decide

/-- The rules point opposite ways, so neither norm is settled over the other. -/
theorem unsettled :
    ¬ Settled fileWithin15Days (notAfter180Days r) ∧ ¬ Settled (notAfter180Days r) fileWithin15Days :=
  ⟨fun h => h.2 .posterior posterior_zpd, fun h => h.2 .express express_zpu⟩

/-- The witness in words: a company files its profit tax return and, 200 days later, finds an error that made it report
less tax than it owed. ZPU čl. 22 st. 4 obliges it to file an amended return within 15 days of finding the error. ZPD
čl. 50: its own 180 days for filing an amended return itself are over, and it only notifies the office (st. 2); filing
the amended return breaks the ZPD, not filing it breaks the ZPU. Both are laws of the Federation. The ZPU's čl. 2 st. 1
gives its provisions on filing returns priority over other laws that regulate it differently; the ZPD is the later law
and does not mention it. Express priority and *lex posterior* point opposite ways, so no reconciling rule decides. On
`Reading.exclusive`. -/
theorem conflict : GenuineConflict fileWithin15Days (notAfter180Days .exclusive) :=
  ⟨witness, collide, unsettled⟩

/-- Control: an error found within the 180 days can be corrected under both laws (file it at once). -/
theorem no_collision_within_180 (r : Reading) (s : Discovery) (h : s.discoveredAfter ≤ 180 + s.shift) :
    ¬ Collide fileWithin15Days (notAfter180Days r) s := by
  intro ⟨_, _, hc⟩
  apply hc (some 0)
  refine ⟨⟨0, rfl, by decide⟩, Or.inr ?_⟩
  intro k hk
  cases hk
  omega

/-- Control: an error that led to an over-reported liability is not under ZPU čl. 22 st. 4. -/
theorem no_collision_overReported (r : Reading) (s : Discovery) (h : s.underReported = false) :
    ¬ Collide fileWithin15Days (notAfter180Days r) s := by
  intro ⟨⟨⟨_, hu⟩, _⟩, _, _⟩
  rw [h] at hu
  exact Bool.noConfusion hu

/-- Control: on the reading that ZPD čl. 50 st. 2 only adds a notice, the taxpayer can notify and file, and the laws
collide nowhere. -/
theorem no_collision_on_noticeAlso (s : Discovery) :
    ¬ Collide fileWithin15Days (notAfter180Days .noticeAlso) s := by
  intro ⟨_, _, hc⟩
  exact hc (some 0) ⟨⟨0, rfl, by decide⟩, Or.inl rfl⟩

end BihLaw.Findings.Bih0568
