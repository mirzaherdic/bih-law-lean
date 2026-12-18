import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409
import BihLaw.Findings.Bih0514

/-!
# BIH-0515: the rulebook of čl. 128 due "šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended twelve years before 44/22 wrote the duty

Brčko distrikt BiH, Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24, official consolidated text; 4/26 applied in `corpus/`), čl. 160b: "Rok za donošenje pravilnika
iz člana 128 zakona je šest mjeseci od dana stupanja na snagu ovog zakona.", with čl. 128 st. 2: "Opšteprihvaćeni
standardi i kriteriji za izbor u zvanja detaljnije se razrađuju pravilnikom koji donosi šef Odjeljenja." The
consolidated text does not mark which law wrote which article; the amending law 44/22 (the Assembly's print, read in
MH-543 and again in MH-557: adopted at the 33rd regular session on 30 November 2022, Broj: 01-02-5725/22) inserted
čl. 160b by its čl. 17 ("Iza člana 160a dodaje se član 160b koji glasi:") and rewrote čl. 128 st. 2 by its čl. 16.
The same law inserted čl. 70a by its čl. 11 ("Iza člana 70 dodaje se novi član 70a koji glasi:"), whose bylaw on
licensing study programmes the šef Odjeljenja adopts "u roku od šest mjeseci od dana stupanja na snagu ovog zakona";
29/18 (adopted 4 July 2018, Broj: 01-02-416/18) inserted čl. 160a by its čl. 18 ("Šef Odjeljenja za obrazovanje
dužan je donijeti podzakonske akte propisane ovim zakonom u roku od šest mjeseci od dana stupanja na snagu ovog
zakona.").

**The reading.** Inside the act, "ovaj zakon" is the Zakon o visokom obrazovanju u Brčko distriktu Bosne i
Hercegovine, whose entry into force čl. 164 states: "Zakon o visokom obrazovanju u Brčko distriktu Bosne i
Hercegovine stupio je na snagu 24. oktobra 2009. godine, a njegove izmjene i dopune 17. jula 2018. godine, 8. maja
2020. godine i 20. decembra 2022. godine." Read so (`Reading.act`, the reading of BIH-0409), the six months ended on
24 April 2010. 44/22 entered into force on 20 December 2022 and 29/18 on 17 July 2018 (čl. 164; each "stupa na
snagu osmog dana od dana objavljivanja", their last articles). The other reading (`Reading.amendingLaw`) counts from
the amending law's entry into force; each duty is then meetable (`amendingLaw_meetable`). The finding rests on the
first reading and says so.
-/

namespace BihLaw.Findings.Bih0515

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- The act in force on 24 October 2009 (čl. 164). -/
def inForceAct : Date := ⟨2009, 10, 24⟩

/-- An amending law: the day the Assembly adopted it and the day it entered into force (čl. 164). -/
structure Amending where
  adopted : Date
  inForce : Date

/-- 44/22: adopted 30 November 2022 (its print), in force 20 December 2022 (čl. 164). -/
def law44 : Amending := ⟨⟨2022, 11, 30⟩, ⟨2022, 12, 20⟩⟩

/-- 29/18: adopted 4 July 2018 (its print), in force 17 July 2018 (čl. 164). -/
def law29 : Amending := ⟨⟨2018, 7, 4⟩, ⟨2018, 7, 17⟩⟩

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (a : Amending) : Reading → Date
  | .act => plusMonths inForceAct 6
  | .amendingLaw => plusMonths a.inForce 6

theorem deadline_act (a : Amending) : deadline a .act = ⟨2010, 4, 24⟩ := by
  show plusMonths inForceAct 6 = _; decide +kernel
theorem deadline_44 : deadline law44 .amendingLaw = ⟨2023, 6, 20⟩ := by decide +kernel
theorem deadline_29 : deadline law29 .amendingLaw = ⟨2019, 1, 17⟩ := by decide +kernel

/-- The šef Odjeljenja on a day, and a bylaw the article charges that office with. -/
structure Situation where
  /-- the addressee is the šef Odjeljenja (za obrazovanje) -/
  sef : Bool
  /-- the day of the situation -/
  day : Date
  /-- the bylaw is one a provision of the amending law that wrote the article provides (for 44/22: the rulebook of
  čl. 128 st. 2 as its čl. 16 rewrote it, or the licensing bylaw of čl. 70a; for 29/18: e.g. the rulebook on the
  Odjeljenje's supervision of čl. 154 st. 7, which its čl. 14 added) -/
  newBasis : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article }

/-- The duty of the article `article`, written by the amending law `a`.

Conditions encoded: the addressee is the šef Odjeljenja, on a day the article governs (from `a`'s entry into force;
the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the bylaw is adopted): a bylaw provided by text older than `a` needs nothing here
(counting it as complying only helps compliance); otherwise the bylaw is adopted on a calendar day no later than the
last day of the six months, and not before the Assembly adopted `a`: a bylaw cannot be adopted under a provision
that is not yet a law's. -/
def adoptAt (article : String) (a : Amending) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := a.inForce.key,
    scope := fun s => s.sef = true ∧ a.inForce ≤ s.day,
    deontic := .duty fun s d =>
      s.newBasis = false ∨ (d.Valid ∧ d ≤ deadline a r ∧ a.adopted ≤ d) }

/-- čl. 160b with čl. 128 st. 2, on the reading the finding rests on. -/
def rulebook128 : Norm Situation Date := adoptAt "čl. 160b" law44 .act

/-- čl. 70a (printed inside čl. 70 in `articles.jsonl`), on the same reading. -/
def licensing : Norm Situation Date := adoptAt "čl. 70a" law44 .act

/-- čl. 160a, on the same reading. -/
def bylaws29 : Norm Situation Date := adoptAt "čl. 160a" law29 .act

/-- On the act's reading the duty is impossible for the šef Odjeljenja on the day the amending law enters into force,
charged with a bylaw that law provides: complying would need the bylaw adopted by 24 April 2010 and not before the
law was adopted (2018 or 2022), and no day is both. -/
theorem impossible (article : String) (a : Amending) (h : deadline a .act < a.adopted) :
    ImpossibleDuty (adoptAt article a .act) := by
  refine (impossibleDuty_iff (n := adoptAt article a .act) rfl).2
    ⟨⟨true, a.inForce, true⟩, ⟨⟨rfl, Nat.le_refl _⟩, by simp [adoptAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between h ⟨h1, h2⟩

/-- The witness of `defect`: the šef Odjeljenja on 20 December 2022, when 44/22 enters into force, with no rulebook
yet under čl. 128 st. 2 as 44/22 rewrote it (a rulebook on the standards and criteria for election to academic
titles). -/
def witness : Situation := ⟨true, ⟨2022, 12, 20⟩, true⟩

theorem defect : ImpossibleDuty rulebook128 := impossible _ _ (by decide +kernel)

theorem defect_70a : ImpossibleDuty licensing := impossible _ _ (by decide +kernel)

theorem defect_160a : ImpossibleDuty bylaws29 := impossible _ _ (by decide +kernel)

/-- Control: counted from the amending law's entry into force, each duty can be met in every situation it governs
(the bylaw adopted on the day the law enters into force, for instance). -/
theorem amendingLaw_meetable (article : String) (a : Amending) (h1 : a.inForce.Valid)
    (h2 : a.adopted ≤ a.inForce) : ¬ ImpossibleDuty (adoptAt article a .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt article a .amendingLaw) rfl
    fun _ _ => ⟨a.inForce, Or.inr ⟨h1, Bih0514.le_plusMonths h1 6, h2⟩⟩

theorem amendingLaw_meetable_160b : ¬ ImpossibleDuty (adoptAt "čl. 160b" law44 .amendingLaw) :=
  amendingLaw_meetable _ _ (by decide) (by decide)

theorem amendingLaw_meetable_70a : ¬ ImpossibleDuty (adoptAt "čl. 70a" law44 .amendingLaw) :=
  amendingLaw_meetable _ _ (by decide) (by decide)

theorem amendingLaw_meetable_160a : ¬ ImpossibleDuty (adoptAt "čl. 160a" law29 .amendingLaw) :=
  amendingLaw_meetable _ _ (by decide) (by decide)

end BihLaw.Findings.Bih0515
