import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0568, cross-check (MH-605)

Second formalization, written without reading `BihLaw.Findings.Bih0568` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.**

* Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (ZPU; Službene novine Federacije BiH 33/02, 28/04,
  57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22), čl. 22 st. 4 (text of 33/02, no amending act touched it):
  "Porezni obveznik koji otkrije da je napravljena greška ili propust na poreznoj prijavi koju je ranije podnio
  ili ju je podnio neko u njegovo ime, a koja je dovela do manje prijavljene porezne obaveze, podnosi izmijenjenu
  poreznu prijavu u kojoj je izvršena ispravka greške ili propusta u roku od petnaest (15) dana od otkrivanja
  greške ili propusta."
* ZPU čl. 2 st. 1: where provisions of this law on, among others, "podnošenje poreznih prijava" are "drugačije
  uređene drugim zakonima u Federaciji, tada će odredbe ovog zakona imati prioritet nad drugim odredbama u
  navedenim oblastima". St. 2 excepts four named acts (sports collectives' debts, default interest on public
  revenue, financial consolidation of companies, war-claim bonds), none of them the Zakon o porezu na dobit.
* ZPU čl. 1 st. 1 and 2: the law is the basis for applying "svih poreznih zakona" and covers all federal,
  cantonal and municipal taxes; čl. 3 tač. (2): "Porezni obveznik - svako lice koje prema poreznim zakonima
  podliježe obavezi plaćanja bilo kojeg poreza"; čl. 3 tač. (11) st. 2: a deadline whose last day is not a
  working day ends on the next working day.
* Zakon o porezu na dobit (ZPD; Službene novine Federacije BiH 15/16, 15/20; čl. 50 is the text of 15/16),
  čl. 50 st. 1: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u roku
  180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi
  koja je prethodno podnesena." St. 2: "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio
  potrebu izmjene porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave."
* ZPD čl. 2 st. 2 tač. a: "porezni obveznik" is "svako lice koje podliježe plaćanju poreza na dobit prema ovom
  zakonu"; čl. 49 st. 1: the profit tax return. ZPD čl. 51 refers to "posebni propisi" for assessment,
  collection, refund, appeals, limitation, misdemeanours "i druge postupke vezane uz porez na dobit"; it names
  no provision of čl. 50 as giving way, and čl. 50 itself regulates the amended return, so it is not read as a
  `yields` clause of čl. 50 (it is a reference for what the ZPD leaves unregulated).

**Dates.** The Government of FBiH's register of laws dates 33/02 to 19.07.2002 and 15/16 to 26.2.2016; both laws
enter into force on the eighth day after publication (ZPU čl. 99, ZPD čl. 62): 27.07.2002 and 05.03.2016.
ZPU čl. 22 st. 4 is unchanged since 33/02; ZPD čl. 50 since 15/16 (15/20 amended only čl. 16, 18, 19 and 49).

**Readings.**

1. *A contrario.* ZPD čl. 50 st. 1 allows the taxpayer to file an amended profit tax return itself ("sam") only
   within 180 days of the first return; st. 2 says what it does when it notices the need afterwards: it informs
   the Tax Administration. St. 1 and 2 are read together as exhaustive: after the 180 days the taxpayer does not
   file the amended return itself but notifies. This is the claim's reading ("afterwards only a notice"); read
   as a bare permission plus a notice duty, st. 1–2 would not forbid filing and there would be no clash (a
   taxpayer could both file and notify). The conflict rests on this reading.
2. ZPU čl. 22 st. 4 binds every taxpayer for every tax (ZPU čl. 1, čl. 3 tač. (2)), so also a profit tax
   taxpayer and its čl. 49 return.
3. ZPD "greške ili dopune podataka" (st. 1) and "potrebu izmjene" (st. 2) cover an error or omission on the
   return; the ZPU's "greška ili propust" that under-reported the tax is one of them.
4. Days are calendar days counted from the first return; the working-day rule of ZPU čl. 3 tač. (11) st. 2 can
   move the end of either period, kept as `ext180` and `ext15` (the witness is far from both ends).
5. The amended return answers an error discovered, so it is filed on or after the day of discovery.

**Priority.** Both norms are FBiH laws. *Express*: ZPU čl. 2 st. 1 gives the ZPU's provisions on filing tax
returns priority over other FBiH laws that regulate it differently (`overrides` of `zpuAmend`, restricted to
FBiH laws other than the four of st. 2). *Posterior*: the ZPD (2016) is later than the ZPU (2002).
*Specialis*: neither scope is narrower (the ZPU duty needs an under-reporting error, the ZPD rule does not; the
ZPD rule needs a profit tax return and the 180 days to have run, the ZPU duty does not). Express points to the
ZPU, posterior to the ZPD: neither is settled, the collision is genuine.
-/

namespace BihLaw.Findings.Bih0568CrossCheck

open BihLaw

/-- A taxpayer that discovers an error on a tax return it filed earlier. Days are counted from the day the
first return was filed. -/
structure Situation where
  /-- a taxpayer of the profit tax (ZPD čl. 2 st. 2 tač. a), hence a "porezni obveznik" of ZPU čl. 3 tač. (2) -/
  profitTaxpayer : Bool
  /-- the return is the profit tax return of ZPD čl. 49 -/
  profitTaxReturn : Bool
  /-- the return was filed earlier by the taxpayer (or, for the ZPU, by someone on its behalf) -/
  filedEarlier : Bool
  /-- the return was the taxpayer's own (ZPD čl. 50 st. 1 "prve porezne prijave" of čl. 49) -/
  ownReturn : Bool
  /-- there is an error or omission on that return ("greška ili propust"; "greške ili dopune podataka") -/
  errorOrOmission : Bool
  /-- the error or omission led to a lower reported tax liability ("dovela do manje prijavljene porezne
  obaveze") -/
  underReported : Bool
  /-- the taxpayer discovered (noticed) it ("otkrije"; "uočio") -/
  discovered : Bool
  /-- the day of discovery, counted from the day the first return was filed -/
  discoveryDay : Nat
  /-- days by which ZPU čl. 3 tač. (11) st. 2 moves the end of the 180 days (last day not a working day) -/
  ext180 : Nat
  /-- days by which ZPU čl. 3 tač. (11) st. 2 moves the end of the 15 days -/
  ext15 : Nat
  deriving Repr, DecidableEq

/-- What the taxpayer does. -/
structure Conduct where
  /-- it files an amended return itself -/
  filesAmended : Bool
  /-- the day it files it, counted from the day the first return was filed -/
  filingDay : Nat
  /-- it notifies the competent unit of the Tax Administration -/
  notifies : Bool
  deriving Repr, DecidableEq

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

def zpu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := zpuAct,
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

/-- The acts ZPU čl. 2 st. 2 takes out of the priority clause of st. 1. -/
def excepted : List String :=
  [ "Zakon o naplati i djelimičnom otpisu dugovanja sportskim kolektivima",
    "Zakon o visini stope zatezne kamate na javne prihode",
    "Zakon o finansijskoj konsolidaciji privrednih društava u Federaciji Bosne i Hercegovine",
    "Odluka o uslovima raspolaganja obveznicama Federacije Bosne i Hercegovine na osnovu ratnih potraživanja pravnih lica" ]

/-- ZPU čl. 22 st. 4: "Porezni obveznik koji otkrije da je napravljena greška ili propust na poreznoj prijavi
koju je ranije podnio ili ju je podnio neko u njegovo ime, a koja je dovela do manje prijavljene porezne
obaveze, podnosi izmijenjenu poreznu prijavu … u roku od petnaest (15) dana od otkrivanja greške ili propusta."

Conditions encoded: a taxpayer; a return filed earlier by it or on its behalf; an error or omission on it; that
led to an under-reported liability; discovered. Duty: file the amended return within 15 days of discovery
(extended by ZPU čl. 3 tač. (11) st. 2). No exception is written.

Priority: ZPU čl. 2 st. 1, "tada će odredbe ovog zakona imati prioritet nad drugim odredbama u navedenim
oblastima" for "podnošenje poreznih prijava" regulated differently by "drugim zakonima u Federaciji", read as
`overrides` FBiH laws other than the ZPU and the acts of čl. 2 st. 2. Entered into force 27.07.2002. -/
def zpuAmend : Norm Situation Conduct :=
  { source := zpu "čl. 22 st. 4",
    enacted := 20020727,
    scope := fun s => s.profitTaxpayer = true ∧ s.filedEarlier = true ∧ s.errorOrOmission = true ∧
      s.underReported = true ∧ s.discovered = true,
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ zpuAct ∧
      src.act ∉ excepted,
    deontic := .duty fun s c => c.filesAmended = true ∧ s.discoveryDay ≤ c.filingDay ∧
      c.filingDay ≤ s.discoveryDay + 15 + s.ext15 }

/-- ZPD čl. 50 st. 1 (a contrario) with st. 2: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu
iz člana 49. ovog zakona u roku 180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške
ili dopune podataka …" and "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu
izmjene porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave."

Conditions encoded: a profit tax taxpayer; its own čl. 49 return filed earlier; an error or omission on it
(the need to amend); noticed after the 180 days (extended by ZPU čl. 3 tač. (11) st. 2) have run. Duty
(reading 1): notify the Tax Administration, and not file the amended return itself after the 180 days. No
exception is written; no clause on priority (čl. 51 is not read as one). Entered into force 05.03.2016. -/
def zpdAfter180 : Norm Situation Conduct :=
  { source := zpd "čl. 50 st. 1 (a contrario), st. 2",
    enacted := 20160305,
    scope := fun s => s.profitTaxpayer = true ∧ s.profitTaxReturn = true ∧ s.filedEarlier = true ∧
      s.ownReturn = true ∧ s.errorOrOmission = true ∧ s.discovered = true ∧ 180 + s.ext180 < s.discoveryDay,
    deontic := .duty fun s c => c.notifies = true ∧
      ¬ (c.filesAmended = true ∧ 180 + s.ext180 < c.filingDay) }

/-- A profit tax taxpayer discovers, 400 days after filing its čl. 49 return, an error that under-reported the
tax; neither period ends on a non-working day. -/
def witness : Situation :=
  { profitTaxpayer := true, profitTaxReturn := true, filedEarlier := true, ownReturn := true,
    errorOrOmission := true, underReported := true, discovered := true, discoveryDay := 400,
    ext180 := 0, ext15 := 0 }

theorem zpu_applies : zpuAmend.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem zpd_applies : zpdAfter180.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩

/-- Whatever the 180-day and 15-day extensions: once the need to amend is discovered after the 180 days, filing
the amended return (which the ZPU requires) is filing after the 180 days (which the ZPD rules out). -/
theorem clash_of_late (s : Situation) (h : 180 + s.ext180 < s.discoveryDay) :
    Deontic.Clash zpuAmend.deontic zpdAfter180.deontic s := by
  intro c ⟨⟨hf, hge, _⟩, ⟨_, hno⟩⟩
  exact hno ⟨hf, by omega⟩

theorem clash : Deontic.Clash zpuAmend.deontic zpdAfter180.deontic witness :=
  clash_of_late witness (by decide)

/-- Lex posterior: the ZPD (in force 05.03.2016) is later than the ZPU (27.07.2002); same order and rank. -/
theorem zpd_posterior : PrevailsBy .posterior zpdAfter180 zpuAmend :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Express: ZPU čl. 2 st. 1 gives the ZPU's provisions on filing returns priority over the ZPD. -/
theorem zpu_express : PrevailsBy .express zpuAmend zpdAfter180 :=
  Or.inr ⟨⟨rfl, rfl, by decide, by decide⟩, rfl, rfl⟩

/-- Neither scope is narrower: the witness with an over-reporting error falls under the ZPD rule only, and the
same error on a return that is not a profit tax return of čl. 49 under the ZPU duty only. -/
theorem zpu_not_narrower : ¬ MoreSpecific zpuAmend zpdAfter180 :=
  not_moreSpecific_of (t := { witness with profitTaxReturn := false }) ⟨rfl, rfl, rfl, rfl, rfl⟩
    (fun h => by simp [zpdAfter180] at h)

theorem zpd_not_narrower : ¬ MoreSpecific zpdAfter180 zpuAmend :=
  not_moreSpecific_of (t := { witness with underReported := false })
    ⟨rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => by simp [zpuAmend] at h)

/-- The rules point opposite ways (express to the ZPU, posterior to the ZPD), so neither is settled. -/
theorem unsettled : ¬ Settled zpuAmend zpdAfter180 ∧ ¬ Settled zpdAfter180 zpuAmend :=
  ⟨fun h => h.2 .posterior zpd_posterior, fun h => h.2 .express zpu_express⟩

/-- The witness: a profit tax taxpayer finds, 400 days after filing its profit tax return, an error that
under-reported the tax. ZPU čl. 22 st. 4 requires it to file an amended return within 15 days of the
discovery; ZPD čl. 50 st. 1 (read a contrario) and st. 2 allow it to file one itself only within 180 days of the
first return and afterwards require a notice to the Tax Administration instead. No conduct honours both. ZPU
čl. 2 st. 1 gives the ZPU priority on filing returns, the ZPD is the later law, and neither scope is narrower:
genuine. -/
theorem conflict : GenuineConflict zpuAmend zpdAfter180 :=
  ⟨witness, ⟨zpu_applies, zpd_applies, clash⟩, unsettled⟩

end BihLaw.Findings.Bih0568CrossCheck
