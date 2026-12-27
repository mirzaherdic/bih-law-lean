import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3415: inaccurate customs document of a natural person without loss of duties: a fixed fine of 1.000 KM (ZPIO čl. 119 st. 2) vs 100 to 500 KM (ZCP čl. 19 st. 4): settled for ZCP

Formalized in MH-2419. **Rejected.** The first part holds what BIH-3415 to 3418 share. Both acts are laws of BiH:
* "ZPIO": Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05, 100/13;
* "ZCP": Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.

**The texts.**
* ZPIO čl. 119 st. 1: 'Prekršaj indirektnih poreza je podnošenje prijava indirektnih poreza ili carinskih isprava koje sadrže nepotpune, netačne ili lažne podatke.'
  St. 2: 'Ako prekršaj iz stava (1) ovog člana ne prouzrokuje ekonomsku štetu UIO ili ne nametne ekonomski rizik javnim prihodima, sankcija … propisuje se u fiksnom
  iznosu od 1.000 KM.' Čl. 112: a reduction of 50 % for full cooperation, no appeal and payment in time.
* ZCP čl. 19 st. 1: '… ako podnese nadležnom carinskom organu ispravu, informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren, a koji
  nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno njihovo plaćanje u manjem iznosu (član 74. ZCPBiH)'; st. 4: 'fizičko lice … od 100,00 KM do 500,00 KM'.
* ZPIO čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona.'
* ZPIO čl. 108 st. 3: 'Prekršaji u carinskoj oblasti propisat će se posebnim zakonom.'

**ZPIO čl. 108 st. 3 decides.** It stands in the general provisions on misdemeanours (Poglavlje II), before the single ones (Poglavlje III), and sends those of the customs area to
a special law. ZCP is that law (čl. 1: 'određuju se prekršaji koje na carinskom području …'). So for a breach that ZCP fines, ZPIO gives way (`yields`), and čl. 2 st. 2 does not
take back what the same law gives away (`overrides` leaves ZCP out). ZCP is also the later law. Nothing points to ZPIO.

**This is an inference, not a clause that says which fine applies.** What supports it:
* the special law was there at once: ZCP čl. 45 repeals a Zakon o carinskim prekršajima of 88/05, the gazette number before ZPIO's (its text is not in the corpus);
* ZPIO čl. 119 and 116, which name customs papers and customs obligations, keep a use: the same declaration serves the other indirect taxes on import (Zakon o porezu na
  dodatu vrijednost čl. 11, 17 st. 1 tač. 4), and a customs breach that the special law does not fine;
* ZCP čl. 43 has the courts apply 'materijalnopravne odredbe ovog zakona'.
Against it: čl. 116 st. 1 and 119 st. 1 fine customs breaches by name, čl. 103 st. 1 counts 'carinska pitanja' among the matters of the chapter, and čl. 108 st. 3 looks to the future.

**ZPIO čl. 103 st. 3** (one act under several rules on sanctions: only the greatest applies) then has nothing to choose from: only one rule applies. If ZPIO did not give way, that
sentence would still have to be overcome before the pair collided (`no_conflict_if_gravest_rule`); it would lead to ZPIO's fine.

**The reading not taken**: neither čl. 108 st. 3 nor čl. 103 st. 3 reaches the case. Then ZPIO's clause and the later date point opposite ways (`conflict_if_no_cl108`).
-/

namespace BihLaw.Findings.Bih3415

open BihLaw

/-! ## Shared by BIH-3415 to 3418 -/

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def zcpAct : String := "Zakon o carinskim prekršajima Bosne i Hercegovine"

def zcpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := zcpAct, gazette := "Službeni glasnik BiH 28/22", article := article }

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

/-- Who is fined, as the ZCP divides offenders (čl. 2 tač. g and the paragraphs of each article). -/
inductive Offender where
  /-- 'pravno lice ili drugo lice' -/
  | legalPerson
  /-- 'odgovorno lice u pravnom licu' -/
  | responsible
  /-- 'fizičko lice koje obavlja samostalnu poslovnu djelatnost' -/
  | trader
  /-- 'fizičko lice' -/
  | natural
  deriving DecidableEq, Repr

section Shared

variable {S : Type}

/-- A fine of the ZCP (in force 14. 5. 2022). It has no clause on other laws. -/
def zcpFine (article : String) (scope : S → Prop) (lo hi : Nat) : Norm S FineKM :=
  { source := zcpSource article, enacted := 20220514, scope := scope, deontic := .duty fun _ f => lo ≤ f ∧ f ≤ hi }

/-- A fine of ZPIO. `yields`: čl. 108 st. 3. `overrides`: čl. 2 st. 2, except against the special law of čl. 108 st. 3. 89/05 was published on 23. 12. 2005; 100/13 did not
change Dio IV. -/
def zpioFine (article : String) (scope : S → Prop) (compliant : S → FineKM → Prop) : Norm S FineKM :=
  { source := zpioSource article, enacted := 20051231, scope := scope
    yields := fun src => src.act = zcpAct
    overrides := fun src => src.act ≠ zcpAct
    deontic := .duty compliant }

/-- Control: ZPIO as if čl. 108 st. 3 did not reach the breaches it fines itself; čl. 2 st. 2 at full strength. -/
def withoutCl108 (n : Norm S FineKM) : Norm S FineKM :=
  { n with yields := fun _ => False, overrides := fun _ => True }

/-- ZPIO čl. 108 st. 3 and the later date settle the pair for ZCP, unless ZPIO's rule is the strictly narrower one. -/
theorem settled_by_cl108 {x y : String} {p q : S → Prop} {lo hi : Nat} {g : S → FineKM → Prop} {t : S} (hq : q t) (hp : ¬ p t) :
    Settled (zcpFine x p lo hi) (zpioFine y q g) := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hp (h.2.2.1 t hq)
  | posterior => exact absurd h.2.2.2.2 (by decide : ¬ (20220514 < 20051231))
  | express => exact h.elim (fun e => e) (fun e => e.1 rfl)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide : ¬ Rank.law.Above Rank.law)
    · exact absurd h.2.1 (by decide : ¬ Rank.law = Rank.constitution)
    · exact h

/-- Settled everywhere: no genuine conflict. -/
theorem not_genuine_of_cl108 {a b : Norm S FineKM} (h : Settled a b) : ¬ GenuineConflict a b :=
  fun ⟨_, hg⟩ => hg.2.1 h

/-- Without čl. 108 st. 3 ZPIO's clause and ZCP's later date point opposite ways. -/
theorem genuine_without_cl108 {x y : String} {p q : S → Prop} {lo hi : Nat} {g : S → FineKM → Prop} {s : S}
    (hc : Collide (zcpFine x p lo hi) (withoutCl108 (zpioFine y q g)) s) :
    GenuineConflict (zcpFine x p lo hi) (withoutCl108 (zpioFine y q g)) :=
  ⟨s, hc, fun h => h.2 .express (Or.inr ⟨trivial, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, (by decide : zcpAct ≠ "Zakon o postupku indirektnog oporezivanja"), (by decide : 0 < 20051231), (by decide : 20051231 < 20220514)⟩⟩

/-- ZPIO čl. 103 st. 3 as an exception of the lighter ZCP rule: 'primjenjuje se propis za najveću sankciju'. For cases in which ZPIO's fine is the greater one. -/
def underGravestRule (graver lighter : Norm S FineKM) : Norm S FineKM :=
  { lighter with exceptions := [{ source := zpioSource "čl. 103 st. 3", holds := graver.scope }] }

/-- If ZPIO did not give way and its čl. 103 st. 3 bound whoever fines, its own graver rule alone would apply. -/
theorem no_conflict_if_gravest (graver lighter : Norm S FineKM) : ¬ GenuineConflict (underGravestRule graver lighter) graver :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_cons_self ..) hc.2.1.1

end Shared

/-! ## BIH-3415 -/

inductive Paper where
  /-- 'prijava indirektnih poreza' -/
  | taxReturn
  /-- 'carinska isprava' -/
  | customsDocument
  /-- another paper handed to the customs authority ('informacija, uvjerenje ili bilo koji drugi dokument') -/
  | otherPaper
  deriving DecidableEq, Repr

/-- A paper handed to the Authority. -/
structure Case where
  offender : Offender
  paper : Paper
  /-- It holds incomplete, incorrect or false data. -/
  inaccurate : Bool
  /-- Duties were avoided or paid in a smaller amount because of it. -/
  dutiesLost : Bool
  /-- Economic damage to the Authority. -/
  damage : Bool
  /-- Economic risk to public revenue. -/
  risk : Bool
  /-- No misdemeanour or no liability (ZPIO čl. 104 st. 2, 3: force majeure, voluntary correction and the like). -/
  excused : Bool
  /-- The conditions of ZPIO čl. 112 are met: half of the fine. -/
  halved : Bool
  deriving Repr

/-- ZPIO čl. 119 st. 1, 2 (quoted above). Conditions: a tax return or customs document; inaccurate; neither damage nor risk (st. 3 takes the cases with either); not excused. -/
def scope119 (c : Case) : Prop :=
  (c.paper = .taxReturn ∨ c.paper = .customsDocument) ∧ c.inaccurate = true ∧ c.damage = false ∧ c.risk = false ∧ c.excused = false

/-- ZCP čl. 19 st. 1, 4 (quoted above). Conditions: natural person; a paper handed to the customs authority; inaccurate; no duties lost. -/
def scope19 (c : Case) : Prop :=
  c.offender = .natural ∧ (c.paper = .customsDocument ∨ c.paper = .otherPaper) ∧ c.inaccurate = true ∧ c.dutiesLost = false

/-- 1.000 KM, or 500 KM under čl. 112. -/
def zpio : Norm Case FineKM := zpioFine "čl. 119 st. 2" scope119 fun c f => f = if c.halved then 500 else 1000
def zcp : Norm Case FineKM := zcpFine "čl. 19 st. 4" scope19 100 500

/-- The rejection. -/
theorem settled : Settled zcp zpio :=
  settled_by_cl108 (t := ⟨.natural, .taxReturn, true, false, false, false, false, false⟩)
    ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩ (fun h => h.2.1.elim (fun e => Paper.noConfusion e) (fun e => Paper.noConfusion e))

theorem not_genuine : ¬ GenuineConflict zcp zpio := not_genuine_of_cl108 settled

/-- A traveller files with the customs declaration an invoice with a wrong detail that changes nothing in the duties. -/
def witness : Case := ⟨.natural, .customsDocument, true, false, false, false, false, false⟩

/-- Reading not taken: 1.000 KM against at most 500 KM. -/
theorem conflict_if_no_cl108 : GenuineConflict zcp (withoutCl108 zpio) :=
  genuine_without_cl108 (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl, rfl⟩,
      fun f ⟨h, h'⟩ => by
        have h' : f = 1000 := h'
        subst h'
        exact absurd h.2 (by decide : ¬ 1000 ≤ 500)⟩

/-- The same reading, with čl. 103 st. 3. -/
theorem no_conflict_if_gravest_rule : ¬ GenuineConflict (underGravestRule (withoutCl108 zpio) zcp) (withoutCl108 zpio) :=
  no_conflict_if_gravest _ _

/-- With the reduction of čl. 112 the two fines meet at 500 KM, whatever čl. 108 says. -/
theorem no_collision_if_halved (c : Case) (h : c.halved = true) : ¬ Collide zcp (withoutCl108 zpio) c :=
  fun hc => hc.2.2 500 ⟨(by decide : 100 ≤ 500 ∧ 500 ≤ 500), by
    show 500 = if c.halved then 500 else 1000
    simp [h]⟩

end BihLaw.Findings.Bih3415
