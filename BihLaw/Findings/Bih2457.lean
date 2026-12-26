import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2457: a civil servant of the Indirect Taxation Authority sues against a final disciplinary or damages decision: 30 days (rulebook čl. 75, 103) vs 60 days (Zakon o upravnim sporovima BiH čl. 19 st. 2)

Formalized in MH-1850. The conflict rests on one open term: that the decision settles an 'upravna stvar'.

Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20; "P"):
* čl. 75: 'Protiv odluke Drugostepene komisije donesene po žalbi ili ako o žalbi na prvostepenu odluku nije odlučeno u propisanom roku, zaposleni može
  podnijeti tužbu nadležnom sudu u roku od 30 dana od dana dostavljanja konačne odluke, odnosno nakon isteka roka za odlučivanje o žalbi.'
* čl. 103: the same words for the second-instance commission for damage.

Zakon o upravnim sporovima Bosne i Hercegovine (Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10; "ZUS"):
* čl. 2 tač. 3: the right to start an administrative dispute have 'državni službenici ako je konačnim upravnim aktom povrijeđeno njihovo pravo iz radnog odnosa';
* čl. 8 st. 2: a final administrative act is one by which an institution 'rješava o izvjesnom pravu ili obavezi građanina ili pravnog lica u nekoj upravnoj stvari';
* čl. 19 st. 2: 'Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje'.

**How far the delegation reaches.** Zakon o Upravi za indirektno oporezivanje (89/05; "ZU") čl. 57 st. 4 lets the director's rulebook regulate 'disciplinski postupak, rokovi, …
kao i ostala pitanja disciplinske i materijalne odgovornosti', and čl. 64 st. 2 the 'postupak za utvrđivanje materijalne odgovornosti'. The procedure ends with the final
decision; the time to go to court belongs to the administrative dispute, which ZUS regulates and for which it leaves no room to another act (čl. 19 st. 2 has no 'ako … nije
drugačije određeno'). So the 60-day norm yields to nothing here.

**The 15 days of the civil service law.** Zakon o državnoj službi u institucijama BiH čl. 63 st. 5: 'Izuzetno, po odredbama ovog zakona i njegovim podzakonskim aktima, … rok za podnošenje
tužbe sudu je 15 dana.' Written as an exception to the 60 days for decisions made under that law. A decision of the Authority's commissions is made under ZU čl. 57 to 64 and P; the civil service
law's chapter on discipline does not apply to the Authority's staff (Zakon o sistemu indirektnog oporezivanja čl. 12 st. 1).

Modelling choices.
* Situation: a second-instance decision on a civil servant's appeal, served, and a lawsuit against it. The silence of the second instance (the other limb of both articles; ZUS čl. 21) is left out.
* The exceptions of ZUS čl. 19 st. 4 and 5 are for foreigners under supervision and asylum: no such decision is in the situation type.
* Conduct: whether the court hears the lawsuit (`true`) or rejects it as late.
-/

namespace BihLaw.Findings.Bih2457

/-- Which of the two second-instance commissions decided. -/
inductive Matter where
  /-- P čl. 75: Drugostepena disciplinska komisija -/
  | disciplinary
  /-- P čl. 103: Drugostepena komisija za štete -/
  | damage
  deriving Repr, DecidableEq

/-- A lawsuit of a civil servant of the Authority against a second-instance decision made on an appeal. -/
structure Suit where
  matter : Matter
  /-- The civil servant claims that the decision breached a right from employment (ZUS čl. 2 tač. 3). -/
  claimsBreach : Bool
  /-- The decision was made under the civil service law and its bylaws ('po odredbama ovog zakona i njegovim podzakonskim aktima'). -/
  underCivilServiceLaw : Bool
  /-- Days from the service of the final decision to the lawsuit. -/
  day : Nat
  deriving Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def disputesSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article }

/-- ZUS čl. 8 st. 2: the dispute lies only against an act that settles a right or duty 'u nekoj upravnoj stvari'. -/
def administrativeMatter : OpenTerm Suit :=
  { term := "u nekoj upravnoj stvari"
    source := disputesSource "čl. 8 st. 2"
    decidedBy := "the Administrative Division of the Court of BiH"
    why := "no law says whether a disciplinary or damages decision against a civil servant of the Authority settles an administrative matter; čl. 2 tač. 3 and P čl. 5 point to it" }

/-- P čl. 75 and 103 (quoted above).

Conditions: a decision of the second-instance commission made on an appeal (the situation type). Compliant: the lawsuit is heard only if brought within 30 days of service. -/
def thirtyDays : Norm Suit Bool :=
  { source := rulebookSource "čl. 75, 103"
    scope := fun _ => True
    deontic := .duty fun s heard => heard = true → s.day ≤ 30 }

/-- ZUS čl. 19 st. 2 with čl. 2 tač. 3 and čl. 8 st. 2 (quoted above).

Conditions: the civil servant claims a breached right from employment, by a final act in an administrative matter (open term), and sues within 60 days. The 15 days of the civil service law
čl. 63 st. 5 are an exception. Allowed: the lawsuit is heard. -/
def sixtyDays : Norm Suit Bool :=
  { source := disputesSource "čl. 19 st. 2"
    scope := fun s => s.claimsBreach = true ∧ administrativeMatter.Holds s ∧ s.day ≤ 60
    exceptions :=
      [{ source := { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
                     gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
                     article := "čl. 63 st. 5" }
         holds := fun s => s.underCivilServiceLaw = true }]
    deontic := .permission fun _ heard => heard = true }

/-- Every lawsuit from the 31st to the 60th day against a decision not made under the civil service law, in either matter. -/
theorem collide_of_day (s : Suit) (h : Determined [administrativeMatter] s) (hb : s.claimsBreach = true)
    (hc : s.underCivilServiceLaw = false) (h₁ : 30 < s.day) (h₂ : s.day ≤ 60) : Collide sixtyDays thirtyDays s := by
  refine ⟨⟨⟨hb, h administrativeMatter (List.mem_singleton.2 rfl), h₂⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl trivial, true, rfl, fun hd => absurd (hd rfl) (by omega)⟩
  intro e he hh
  cases List.mem_singleton.1 he
  have hh' : s.underCivilServiceLaw = true := hh
  rw [hc] at hh'
  cases hh'

/-- A civil servant, dismissed by the second-instance disciplinary commission under ZU and P, sues on the 45th day. -/
def witness : Suit := { matter := .disciplinary, claimsBreach := true, underCivilServiceLaw := false, day := 45 }

/-- A civil servant of the Authority, dismissed by a final disciplinary decision, sues on the 45th day after service claiming a breach of a right from employment. If the decision
settles an administrative matter, the law lets the court hear the lawsuit (60 days); the rulebook has it late (30 days). A bylaw against a law, neither yielding: genuine. -/
theorem conflict (h : Determined [administrativeMatter] witness) : GenuineConflict sixtyDays thirtyDays :=
  ⟨witness, collide_of_day witness h rfl rfl (by decide) (by decide),
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply; it does not reconcile the two. -/
theorem law_prevails (s : Suit) (ha : sixtyDays.applies s) (hb : thirtyDays.applies s) : Prevails sixtyDays thirtyDays s :=
  (superior_beats_posterior (a := sixtyDays) (b := thirtyDays) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- Control: if the 15 days of the civil service law governed the decision, the 60 days would not apply and this pair would not collide. -/
theorem no_collision_under_civil_service_law (s : Suit) (h : s.underCivilServiceLaw = true) : ¬ Collide sixtyDays thirtyDays s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2457
