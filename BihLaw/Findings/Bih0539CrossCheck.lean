import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0539, cross-check (MH-574)

Second formalization, written without reading `BihLaw.Findings.Bih0539` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-574 and the texts in `corpus/state/`.

**The texts.**

* Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13; 100/13 touches none of the
  articles used here), čl. 23 st. 1: "Supsidijarnu odgovornost za obavezu duga indirektnog poreza, pored
  odgovornosti propisane u članu 22. stav (1) tačka a) ovog zakona, imaju stvarni i pravni upravnik pravnog lica
  koji: a) nisu preduzeli odgovarajuće mjere koje su u njihovoj nadležnosti kako bi učinili da pravno lice poštuje
  obaveze indirektnih poreza, b) …, c) …, d) odgovornost iz stava (1) ovog člana proširit će se na sankcije za:
  1) stvarne i pravne upravnike pravnih lica koja su prekinula svoje djelatnosti ako upravnik nije preduzeo
  odgovarajuće mjere za plaćanje neplaćene obaveze ili je sklopio bilo kakve ugovore ili preduzeo mjere koje su
  prouzrokovale neplaćanje. Odgovornost će se proširiti samo na one neplaćene obaveze u momentu prekida
  djelatnosti, …"
* the same law, čl. 21 st. 5: "Odgovornost se neće proširiti na sankcije, osim ako nije drugačije propisano
  zakonom." čl. 23 st. 1 tač. d podtač. 1 is such an other provision, in the law itself; čl. 21 st. 7: "Ako su dva
  ili više lica pojedinačno, solidarno ili supsidijarno odgovorna za isti dug, ukupan iznos duga može se
  potraživati od bilo kojeg lica." So, where podtač. 1 applies, the sanctions may be claimed from the manager
  (the permission). čl. 21 st. 6 requires an administrative act declaring the additional liability first.
* Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20), čl. 15 st. 3:
  "Supsidijarna odgovornost se neće proširiti na sankcije izrečene glavnom dužniku, osim ukoliko sankcija nije
  izrečena zbog učešća supsidijarno odgovornog lica u činjenju prekršaja." Its st. 1 names whose subsidiary
  liability it means: "supsidijarno odgovorno lice iz člana 23. Zakona o postupku indirektnog oporezivanja". So
  sanctions imposed on the principal debtor may not be claimed from a subsidiarily liable person, unless the
  sanction was imposed for that person's participation in the offence (the prohibition; the exception is written
  in the same sentence, so it is a condition of the norm's scope).

**Conditions encoded.** Both norms: the person is a de facto or legal manager subsidiarily liable under čl. 23
st. 1 (read narrowly, so that podtač. 1 extends a liability st. 1 already gives: `liableUnder23`), and the
sanction was imposed on the principal debtor, the legal person. The law adds: the legal person ceased its
activity, the manager took no proper measures to pay (or concluded contracts or took measures that caused the
non-payment), the sanction was unpaid when the activity ceased, and the liability was declared (čl. 21 st. 6). The
Pravilnik adds: the sanction was not imposed for the person's participation in the offence.

**Priority.** The law outranks the bylaw (the Pravilnik is adopted under ZPNIP čl. 23 st. 3 to implement the
enforced-collection rules). Specialis and posterior do not reach across ranks and neither norm yields to the other,
so the collision is genuine (`unsettled_of_rank_ne`): the Pravilnik is unlawful where it collides.
-/

namespace BihLaw.Findings.Bih0539CrossCheck

open BihLaw

/-- A claim, by UIO, of a sanction imposed on a legal person against a manager of it. -/
structure Situation where
  /-- the person is a de facto or legal manager ("stvarni i pravni upravnik") of the legal person, subsidiarily
  liable under ZPIO čl. 23 st. 1 -/
  liableUnder23 : Bool
  /-- the sanction was imposed on the principal debtor, the legal person ("sankcije izrečene glavnom dužniku") -/
  sanctionOnPrincipal : Bool
  /-- "pravnih lica koja su prekinula svoje djelatnosti" -/
  legalPersonCeased : Bool
  /-- "nije preduzeo odgovarajuće mjere za plaćanje neplaćene obaveze ili je sklopio bilo kakve ugovore ili
  preduzeo mjere koje su prouzrokovale neplaćanje" -/
  noMeasuresToPay : Bool
  /-- "samo na one neplaćene obaveze u momentu prekida djelatnosti": the sanction was unpaid then -/
  unpaidAtCessation : Bool
  /-- the additional liability was declared by an administrative act (ZPIO čl. 21 st. 6) -/
  liabilityDeclared : Bool
  /-- "sankcija … izrečena zbog učešća supsidijarno odgovornog lica u činjenju prekršaja" -/
  participatedInOffence : Bool

/-- Whether UIO claims the sanction from the manager. -/
structure Conduct where
  claimSanction : Bool

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza"
    gazette := "Službeni glasnik BiH 35/20"
    article }

/-- ZPIO čl. 23 st. 1 tač. d podtač. 1 (with čl. 21 st. 5 and 7): the manager's liability extends to the
sanctions, so UIO may claim them from him. -/
def lawExtends : Norm Situation Conduct :=
  { source := zpio "čl. 23 st. 1 tač. d podtač. 1"
    scope := fun s =>
      s.liableUnder23 = true ∧ s.sanctionOnPrincipal = true ∧ s.legalPersonCeased = true ∧
      s.noMeasuresToPay = true ∧ s.unpaidAtCessation = true ∧ s.liabilityDeclared = true
    deontic := .permission fun _ c => c.claimSanction = true }

/-- Pravilnik čl. 15 st. 3: subsidiary liability does not extend to sanctions imposed on the principal debtor,
unless imposed for the person's participation in the offence; UIO may not claim them. -/
def bylawExcludes : Norm Situation Conduct :=
  { source := pravilnik "čl. 15 st. 3"
    enacted := 20200627
    scope := fun s =>
      s.liableUnder23 = true ∧ s.sanctionOnPrincipal = true ∧ s.participatedInOffence = false
    deontic := .duty fun _ c => c.claimSanction = false }

/-- The witness: a legal person ceased its activity owing a sanction imposed on it for an offence its manager took
no part in; the manager, subsidiarily liable under čl. 23 st. 1, took no proper measures to pay it, and his
liability was declared. The law lets UIO claim the sanction from him; the Pravilnik forbids it. -/
def witness : Situation :=
  { liableUnder23 := true, sanctionOnPrincipal := true, legalPersonCeased := true, noMeasuresToPay := true
    unpaidAtCessation := true, liabilityDeclared := true, participatedInOffence := false }

/-- The law permits what the Pravilnik forbids, and no reconciling rule decides it. -/
theorem conflict : GenuineConflict lawExtends bylawExcludes :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, fun _ he => nomatch he⟩,
     ⟨⟨rfl, rfl, rfl⟩, fun _ he => nomatch he⟩,
     ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where the sanction was imposed for the manager's participation in the offence, the norms do not collide. -/
theorem no_collision_if_participated (s : Situation) (h : s.participatedInOffence = true) :
    ¬ Collide lawExtends bylawExcludes s := by
  intro ⟨_, ⟨⟨_, _, hp⟩, _⟩, _⟩
  rw [h] at hp
  cases hp

end BihLaw.Findings.Bih0539CrossCheck
