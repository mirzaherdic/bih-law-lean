import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3601 (rejected): which Brčko court reviews at first instance whether an act agrees with the Statute and the laws: the Basic Court (Zakon o sudovima čl. 21 st. 3) vs the Appellate Court (Zakon o postupku ocjene usklađenosti pravnih akata čl. 2)

Rejected in MH-2439.

* Zakon o sudovima čl. 21: 'Osnovni sud je nadležan: … (3) U građanskim predmetima da u prvom stepenu sudi: … - u sporovima za ocjenu
  statutarnosti i zakonitosti.'
* Zakon o postupku ocjene usklađenosti pravnih akata (20/10) čl. 2: 'Apelacioni sud Distrikta je nadležan da ocijeni: a) da li je bilo koji
  zakon Distrikta, podzakonski akt ili bilo koji drugi pravni akt bilo koje institucije Distrikta u skladu sa Statutom; b) … u skladu sa
  zakonom Distrikta'. Čl. 1 st. 2: 'Ne može se voditi postupak ocjene usklađenosti upravnog akta ili drugog pojedinačnog pravnog akta, osim
  ako zakonom nije osigurano pravo na žalbu, sudska zaštita ili drugi vid pravne zaštite.'

Which act wrote the item of čl. 21 (read in the Assembly's register): 19/07 printed 'u sporovima za ocjenu ustavnosti, statutarnosti i
zakonitosti'; 39/09 čl. 2 only struck 'ustavnosti' and the comma ('U članu 21, tačka 3), alineja 6, brišu se riječ “ustavnosti” i zarez');
31/11 changed čl. 38 st. 1 and čl. 42 and nothing else. So the item is of 5 January 2010 at the latest (čl. 76). The review law was
enacted by the Supervisor's order of 4 June 2010 and is later. Both are laws of the District, and no clause of the law on courts keeps the
item: its čl. 6 st. 4 itself leaves these proceedings to a special law ('propisuju se posebnim zakonom'). The later law prevails.

Its conditions are also the narrower ones: it leaves out individual acts for which another remedy exists, and the item of čl. 21 does not.
If they were equal, the later date alone would settle the pair (`settled_if_same_scope`).
-/

namespace BihLaw.Findings.Bih3601

/-- The act whose agreement with the Statute or a law of the District is disputed. -/
inductive Disputed where
  /-- A law or a bylaw of the District. -/
  | general
  /-- An individual act for which the laws give no appeal, court or other protection. -/
  | individualUnprotected
  /-- An individual act for which they give one (outside the review law, čl. 1 st. 2). -/
  | individualProtected
  deriving Repr, DecidableEq

/-- The court that tries the dispute at first instance. -/
inductive Court where
  | basic
  | appellate
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

/-- Čl. 21 st. 3, last item (quoted above), in force in this wording since 5 January 2010. No condition beyond the kind of dispute.
Compliant: the Basic Court tries it. -/
def basicCourt : Norm Disputed Court :=
  { source := courts "čl. 21 st. 3"
    enacted := 20100105
    scope := fun _ => True
    deontic := .duty fun _ c => c = .basic }

/-- Review law čl. 2 tač. a and b with čl. 1 st. 2 (quoted above). In force on the eighth day after publication (čl. 55); that day was not
found, so `enacted` is the day of the Supervisor's order, the earliest possible. Compliant: the Appellate Court reviews the act. -/
def appellateCourt : Norm Disputed Court :=
  { source :=
      { jurisdiction := .brcko, rank := .law,
        act := "Zakon o postupku ocjene usklađenosti pravnih akata Brčko Distrikta BiH",
        gazette := "Službeni glasnik Brčko distrikta BiH 20/10", article := "čl. 2" }
    enacted := 20100604
    scope := fun d => d ≠ .individualProtected
    deontic := .duty fun _ c => c = .appellate }

/-- The two rules do name different courts for the review of a bylaw … -/
theorem collide : Collide basicCourt appellateCourt .general :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (fun h => Disputed.noConfusion h),
   fun _ ⟨h1, h2⟩ => Court.noConfusion (h1.symm.trans h2)⟩

/-- … but the review law is later and narrower, and nothing points back. -/
theorem settled : Settled appellateCourt basicCourt := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.1 .individualProtected trivial rfl
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

theorem not_genuine : ¬ GenuineConflict appellateCourt basicCourt :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- Control: with equal conditions the later date alone settles the pair. -/
theorem settled_if_same_scope : Settled { appellateCourt with scope := fun _ => True } basicCourt := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 trivial
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3601
