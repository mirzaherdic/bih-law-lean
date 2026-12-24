import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1166: how long a former namještenik of the SBK Ministry of Internal Affairs keeps official secrets (SBK Zakon o unutarnjim poslovima čl. 60 st. 1 vs FBiH Zakon o namještenicima čl. 11 st. 1)

Rejected candidate, proved here (MH-938); counterpart of BIH-1162 (HNK).

SBK Zakon o unutarnjim poslovima:
* čl. 60 st. 1: 'Djelatnik Ministarstva dužan je službene dokumente i radnje držati u tajnosti. Obveza držanja u tajnosti traje i po
  prestanku radnog odnosa.' St. 2 calls the object 'službena tajna' and leaves closer rules to the minister.
* čl. 55: 'Zakoni, drugi propisi i opći akti kojima su uređeni radni odnosi, plaće, zdravstveno i mirovinsko osiguranje za djelatnike
  u tijelima uprave Kantona, primjenjuju se i za djelatnike Ministarstva, ako zakonom nije drugačije propisano.'

FBiH Zakon o namještenicima (ZN) čl. 11 st. 1: 'Namještenik je dužan čuvati službenu tajnu predviđenu zakonom ili drugim propisima
i ta obaveza važi najduže jednu godinu po prestanku radnog odnosa, ako ga rukovodilac organa državne službe te obaveze ne oslobodi
ranije.'

The candidate reads čl. 60 st. 1 as a duty without end. The text does not say that: it says that the duty *also* lasts after the
employment has ended, and names no period and no 'trajno'. The SBK law has no counterpart of HNK čl. 79 st. 4 (questions it does not
regulate go to the federal law), which decided BIH-1162. It does not need one: ZN applies to the employee by its own čl. 1, its
maximum is written for every official secret 'predviđenu zakonom ili drugim propisima', so also for one the SBK law sets, and čl. 55
of the SBK law itself applies the staff laws to the Ministry where no law says otherwise; on the length of the duty čl. 60 says
nothing otherwise. The two articles then speak of one duty: it lasts after the employment, for one year at most (`compatible`). On
the candidate's reading they collide (`literal_genuine`).

Modelling choices.
* Conduct: the period after the employment for which the duty is taken to last. Čl. 60 asks that there be one; čl. 11 st. 1 caps it.
* An earlier release by the head (čl. 11 st. 1, 2) is left out of the situations for both norms alike.
* Data other laws protect (classified data, personal data, criminal procedure) follow those laws and are outside.
-/

namespace BihLaw.Findings.Bih1166

open BihLaw

/-- A former namještenik of the SBK Ministry of Internal Affairs, not released from the duty, and a matter known from the work. -/
structure Case where
  /-- It is one of the Ministry's 'službeni dokumenti i radnje'. -/
  ministryMatter : Bool
  /-- It is an official secret set by law or other rules ('službena tajna predviđena zakonom ili drugim propisima'). -/
  officialSecret : Bool
  deriving DecidableEq, Repr

/-- How long the duty of secrecy is taken to last after the employment. -/
inductive Period where
  /-- That many months (0: it ends with the employment). -/
  | months (n : Nat)
  /-- Without end. -/
  | endless
  deriving DecidableEq, Repr

def sbkSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
    article := "čl. 60 st. 1" }

/-- SBK čl. 60 st. 1 as written (quoted above).

Conditions encoded: staff of the Ministry (the situation type); one of its official documents or actions. Compliant: the duty goes on
after the employment, that is, it does not end with it. -/
def cantonal : Norm Case Period :=
  { source := sbkSource
    enacted := 19970314
    scope := fun c => c.ministryMatter = true
    deontic := .duty fun _ p => p ≠ .months 0 }

/-- SBK čl. 60 st. 1 on the candidate's reading: the duty lasts without end. -/
def cantonalEndless : Norm Case Period :=
  { cantonal with deontic := .duty fun _ p => p = .endless }

/-- ZN čl. 11 st. 1 (quoted above).

Conditions encoded: a former namještenik of a cantonal body, not released (the situation type); an official secret set by law or other
rules. Compliant: the duty lasts one year at most. -/
def federal : Norm Case Period :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 11 st. 1" }
    enacted := 20050816
    scope := fun c => c.officialSecret = true
    deontic := .duty fun _ p => ∃ n, p = .months n ∧ n ≤ 12 }

/-- A duty that lasts one year after the employment honours both articles in every situation. The rejection of BIH-1166, proved. -/
theorem compatible (c : Case) : ¬ Collide cantonal federal c :=
  fun ⟨_, _, h⟩ => h (.months 12) ⟨(by intro e; cases e), 12, rfl, Nat.le_refl _⟩

theorem no_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨c, h, _⟩ => compatible c h

/-- A document of the Ministry that its rules make an official secret. -/
def witness : Case := { ministryMatter := true, officialSecret := true }

/-- The candidate's reading: were the cantonal duty without end, the two would conflict. -/
theorem literal_genuine : GenuineConflict cantonalEndless federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h, _, h', _⟩ => Period.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1166
