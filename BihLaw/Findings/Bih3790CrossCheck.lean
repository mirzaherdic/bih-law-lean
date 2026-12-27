import BihLaw.Defeasible

/-!
# BIH-3790, blind cross-check (MH-2561)

Independent second formalization, from the claim and the corpus text only. A party tells the police thirty hours before that it will hold an
election rally on a square in Republika Srpska. The state election law (čl. 7.1b, added by 24/24 čl. 77) asks for 24 hours; the entity's law on
public assembly for five days, exceptionally 48 hours.
-/

namespace BihLaw.Findings.Bih3790CrossCheck

structure Situation where
  /-- the organiser is a party, coalition, list of independent candidates or independent candidate standing in the election -/
  politicalSubject : Bool
  /-- a public gathering to win the support of voters (čl. 7.1b st. 1 tač. b), so also one 'radi javnog izražavanja političkih … uvjerenja'
  (RS čl. 8 st. 1) -/
  electionRally : Bool
  /-- within the campaign (čl. 1.1a tač. 7) -/
  inCampaign : Bool
  inRepublikaSrpska : Bool
  /-- held in the open at a suitable public place (RS čl. 2, 3) and at none of the places of čl. 12 -/
  inOpen : Bool
  /-- a gathering for public expression of beliefs and interests (RS čl. 8 st. 1) -/
  expressesBeliefs : Bool
  /-- there are 'naročito opravdani razlozi' for a later report (RS čl. 9 st. 4). The result does not depend on it: `late_in_every_case` -/
  specialReasons : Bool

/-- What the organiser does. -/
structure Conduct where
  /-- hours between the notice to the police and the start; 0 without notice -/
  noticeHours : Nat
  /-- the notice explains why the time of five days was missed -/
  explained : Bool
  held : Bool
  deriving DecidableEq

/-- Izborni zakon čl. 7.1b st. 1: the political subjects 'imaju pravo: … b) organizirati i održavati javne skupove na kojima mogu slobodno iznositi
svoje stavove kako bi stekli podršku birača'; st. 2: 'Za javni skup iz tačke b) prethodnog stava nije potrebno odobrenje nadležnog organa, s tim
što je organizator dužan dvadeset i četiri (24) sata prije održavanja takvog skupa o tome obavijestiti organ nadležan za održavanje javnog reda i
mira.' A right with its one condition: a rally told of 24 hours before may be held. Čl. 7.1a gives it 'na teritoriji cijele Bosne i
Hercegovine'. -/
def mayHold : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Izborni zakon Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
      article := "čl. 7.1b st. 1 tač. b, st. 2" }
  scope s := s.politicalSubject = true ∧ s.electionRally = true ∧ s.inCampaign = true
  deontic := .permission fun _ c => c.held = true ∧ 24 ≤ c.noticeHours

/-- RS Zakon o javnom okupljanju čl. 9 st. 2: 'Prijava … podnosi se najkasnije pet dana prije početka održavanja mirnog okupljanja'; st. 4:
'Izuzetno …, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48 sati prije početka …, uz obrazloženje neprijavljivanja u
roku'. Čl. 13 st. 1 tač. b: the police 'će rješenjem zabraniti održavanje', if it 'nije blagovremeno i uredno prijavljen'; čl. 21 tač. d lets them
stop it, čl. 31 st. 1 tač. a and v and čl. 32 fine it. Exception, čl. 11: meetings of registered parties 'koji se održavaju u zatvorenim
prostorijama' are not reported. -/
def mustReport : Norm Situation Conduct where
  source :=
    { jurisdiction := .rs, rank := .law
      act := "Zakon o javnom okupljanju"
      gazette := "Službeni glasnik Republike Srpske 118/08"
      article := "čl. 9 st. 1, 2 i 4, čl. 13 st. 1 tač. b" }
  scope s := s.inRepublikaSrpska = true ∧ s.expressesBeliefs = true
  exceptions := [{ source := { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju"
                               gazette := "Službeni glasnik Republike Srpske 118/08", article := "čl. 11" }
                   holds := fun s => s.inOpen = false }]
  deontic := .duty fun s c =>
    c.held = true → 120 ≤ c.noticeHours ∨ (s.specialReasons = true ∧ c.explained = true ∧ 48 ≤ c.noticeHours)

/-- A certified party holds a campaign rally on the town square; the special reasons are left open. -/
def witness (reasons : Bool) : Situation :=
  { politicalSubject := true, electionRally := true, inCampaign := true, inRepublikaSrpska := true, inOpen := true,
    expressesBeliefs := true, specialReasons := reasons }

/-- Norms of two legal orders with no clause between them: the entity law's 'Samo ovim zakonom mogu se propisati ograničenja' (čl. 5) speaks of
limits, not of rights another law gives. -/
theorem unsettled : ¬ Settled mayHold mustReport ∧ ¬ Settled mustReport mayHold :=
  unsettled_of_order_ne (by simp [mayHold, mustReport]) (fun h => h) (fun h => h)

/-- Notice thirty hours before, with or without special reasons and an explanation. -/
theorem late_in_every_case (reasons : Bool) : GenuineConflictAt mayHold mustReport (witness reasons) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ⟨30, true, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [mayHold, witness]
  · simp [mustReport, witness]
  · simp [mustReport, witness]
  · simp
  · simp

/-- The rally is an election rally (čl. 7.1b) and a peaceful assembly in the open (RS čl. 8). Held after thirty hours' notice it is a right under
the state law, and must be banned under the entity law. -/
theorem conflict : GenuineConflict mayHold mustReport := ⟨witness false, late_in_every_case false⟩

/-- Control: notice five days before honours both, so the organiser can avoid the collision by giving up the shorter time. -/
theorem five_days_honours_both (reasons : Bool) :
    (24 ≤ (Conduct.mk 120 false true).noticeHours) ∧
      (120 ≤ (Conduct.mk 120 false true).noticeHours ∨ (reasons = true ∧ false = true ∧ 48 ≤ 120)) := by
  simp

/-- Čl. 7.1b st. 2 read as a duty of notice only, which leaves room for longer times in other laws. -/
def onlyDuty : Norm Situation Conduct :=
  { mayHold with deontic := .duty fun _ c => c.held = true → 24 ≤ c.noticeHours }

/-- Control: then nothing collides. The paragraph states the notice as the one condition of a right that needs no approval, so the finding does
not take this reading. -/
theorem no_collision_if_only_duty : ¬ GenuineConflict onlyDuty mustReport := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨120, false, true⟩ ⟨fun _ => by simp, fun _ => Or.inl (by simp)⟩

/-- Control: a party meeting indoors is not reported at all in Republika Srpska, and nothing collides. -/
theorem no_collision_indoors (s : Situation) (h : s.inOpen = false) : ¬ GenuineConflictAt mayHold mustReport s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

end BihLaw.Findings.Bih3790CrossCheck
