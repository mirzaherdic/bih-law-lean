import BihLaw.Findings.Bih2179

/-!
# BIH-2183: a convicted person may not become a police officer in Hercegovačko-neretvanski kanton, without a limit of time (Zakon o policijskim službenicima čl. 47, čl. 46 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1602, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question, the readings not taken) and BIH-2179 (`BihLaw/Findings/Bih2179.lean`: the candidate, the security
obstacle, the two witnesses after prison). This module also holds what BIH-2200 and BIH-2214 share: the offence of an applicant, the federal norms and the
bar for applicants, the shape of the unworthiness rule, and the general theorems.

**The cantonal law.** Zakon o policijskim službenicima Hercegovačko-neretvanske županije, Narodne novine Hercegovačko-neretvanske županije 9/07 (14. 11. 2007),
9/12, 7/19, 5/22, 12/22, 5/23, 12/25, in force on the eighth day after publication, 22. 11. 2007 (čl. 138).
* čl. 46: 'Kako bi bila uposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … b) životna dob između 18 i 30 godina za početni
  čin policajac i do 35 godina za početni čin mlađi inspektor; … f) da protiv nje nije pokrenut kazneni postupak i da nije postala pravomoćna kazna zatvora
  za kazneno djelo, osim za kazneno djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvom,'
* čl. 47 st. 1: 'Pored općih uvjeta iz članka 46. ovog Zakona, kandidat za upošljavanje u policijski organ mora da ispunjava i poseban uvjet: a) da je osoba
  dostojna za obavljanje poslova policijskog službenika. Nije dostojna za obavljanje policijskih poslova osoba protiv koje se vodi kazneni postupak za kaznena
  djela za koja se goni po službenoj dužnosti ili koja je pravomoćnom presudom osuđena za kazneno djelo učinjeno iz koristoljublja ili nečasnih pobuda;
  osoba koja je osuđena zbog kaznenog djela ugrožavanja prometa na cestama učinjenog pod dejstvom alkohola, droge ili drugih psihoaktivnih materija; osoba
  koja je kažnjena za prekršaj …; osoba čije dosadašnje ponašanje, navike ili sklonosti ukazuju na nepouzdanost … Dostojnost … utvrđuje se provjerom koju
  obavlja nadležna policijska stanica sukladno pravilniku …'
* čl. 53a: the candidates 'upućuju se na liječnički pregled i sigurnosnu provjeru sukladno Zakonu o zaštiti tajnih podataka'.
Not claimed: pending proceedings, misdemeanours, and unworthiness because of conduct or habits.

**Is čl. 47 still a legal consequence that follows 'po sili zakona' (KZ čl. 117 st. 3)? Yes, taken so.** The law itself says who 'nije dostojna' and leaves no
choice about what follows; the police station checks facts ('provjerom'), among them the conviction. Conduct and habits are a separate ground, so a conviction
alone is enough. On the other reading čl. 117 st. 2 does not reach čl. 47 and the case after a fine falls (`no_conflict_after_fine_if_not_consequence`);
the case after prison, which rests on čl. 46 tač. f, stands on both (`conflict_if_not_consequence`).

**Two grounds of čl. 47, one open.** 'iz koristoljublja ili nečasnih pobuda' is a motive the law does not define: an open term (`baseMotive`), needed by
`conflict_after_fine_for_gain` alone. Endangering traffic under the influence is named by the law itself, so `conflict_after_fine` needs no such judgment.

**The security obstacle** (čl. 53a; state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b: a final sentence of three months of prison or more) is treated as in
BIH-2179: the main witness was sentenced to two months and has none. A fine is none either.

**The witnesses after a fine.** Aged 25, over 21 at the offence, so the special law for younger adults (KZ čl. 14 st. 2) does not come in.
* Endangering public traffic, KZ čl. 332 st. 1 ('kaznom zatvora do pet godina'), driving under the influence of alcohol: with no least punishment named, a
  fine may be imposed instead of prison (čl. 51 st. 1 tač. f).
* Theft, čl. 286 st. 1 ('novčanom kaznom ili kaznom zatvora do tri godine').
A suspended sentence is treated alike by both laws (`conflict_after_suspended`).
-/

namespace BihLaw.Findings.Bih2183

open BihLaw Bih1792 Bih2179

/-! ## Shared: applicants with the offence of their conviction -/

/-- A candidate for the police with what čl. 47 (and TK čl. 53) asks about the offence. -/
structure Applicant where
  candidate : Candidate
  /-- An offence against the safety of traffic was committed under the influence of alcohol, drugs or other psychoactive substances. -/
  underInfluence : Bool
  deriving Repr

/-- The age limits: 18 to `lim` for 'policajac', up to 35 for 'mlađi inspektor'. -/
def AgeWithin (lim : Nat) (a : Applicant) : Prop :=
  18 ≤ a.candidate.age ∧ a.candidate.age ≤ (if a.candidate.juniorInspector then 35 else lim)

/-- A federal permission of BIH-1792 (`rehabilitationUnder`, `noConsequenceUnder`), for applicants to the police. Conditions: those of the shared norm, the other
conditions of the post among them; the age limits; no security obstacle. Exceptions: those of the shared norm. Allowed: admitting the person. -/
def forApplicants (n : Norm Case Decision) (lim : Nat) : Norm Applicant Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun a => n.scope a.candidate.person ∧ AgeWithin lim a ∧ noObstacle a.candidate
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun a => e.holds a.candidate.person }
    deontic := .permission fun _ d => d = .accept }

/-- A cantonal bar for applicants to the police without a limit of time. Conditions: a candidate for the police; a conviction the provision `covers`; the
conviction not deleted (KZ čl. 125 st. 7). Exceptions: `exc`. Compliant: not admitting the person. -/
def applicantBar (src : Source) (inForce : Nat) (covers : Applicant → Prop) (exc : List (Exception Applicant)) : Norm Applicant Decision :=
  { source := src
    enacted := inForce
    scope := fun a => a.candidate.person.post = .policeEntry ∧ covers a ∧ ¬ a.candidate.person.Deleted
    exceptions := exc
    deontic := .duty fun _ d => d = .shutOut }

/-- 'pravomoćna kazna zatvora'. A suspended sentence, in which the punishment is fixed but not carried out (KZ čl. 62 st. 1), is left out, in favour of no
conflict. -/
def sentencedToPrison (a : Applicant) : Prop := a.candidate.person.sanction.IsPrison

/-- 'osim za kaznena djela protiv sigurnosti prometa'. -/
def trafficExcepted (src : Source) : Exception Applicant :=
  { source := src, holds := fun a => a.candidate.trafficOffence = true }

/-- The convictions of the unworthiness rule: 'osuđena za kazneno djelo učinjeno iz koristoljublja ili nečasnih pobuda' or 'osuđena zbog kaznenog djela
ugrožavanja prometa na cestama učinjenog pod dejstvom alkohola, droge ili drugih psihoaktivnih materija'. -/
def Unworthy (motive : OpenTerm Applicant) (a : Applicant) : Prop :=
  Convicted a.candidate.person.sanction ∧ (motive.Holds a ∨ (a.candidate.trafficOffence = true ∧ a.underInfluence = true))

/-- `shortSentence` of BIH-2179: two months of prison for light bodily injury, served eleven years ago; a later offence, punished with a fine, stopped the
deletion; now 33. -/
def afterShortPrison : Applicant := { candidate := shortSentence, underInfluence := false }

/-- A person of 25 who applies for the rank 'policajac', convicted last year. -/
def recent (person : Case) (traffic underInfluence : Bool) : Applicant :=
  { candidate := { person := person, age := 25, juniorInspector := false, trafficOffence := traffic }, underInfluence := underInfluence }

/-- A suspended sentence, the probation still running. -/
def onProbation : Case :=
  { post := .policeEntry, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

theorem onProbation_not_deleted : ¬ onProbation.Deleted := fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-- An applicant whom both a federal permission and the bar reach is a genuine conflict. -/
theorem genuine_of_applies {n : Norm Case Decision} {lim : Nat} {src : Source} {inForce : Nat} {covers : Applicant → Prop}
    {exc : List (Exception Applicant)} (canton : String) (hn : n.source.jurisdiction = .fbih) (hj : src.jurisdiction = .canton canton) (a : Applicant)
    (happ : n.applies a.candidate.person) (hage : AgeWithin lim a) (hobs : noObstacle a.candidate) (hpost : a.candidate.person.post = .policeEntry)
    (hcov : covers a) (hdel : ¬ a.candidate.person.Deleted) (hexc : ∀ e ∈ exc, ¬ e.holds a) :
    GenuineConflict (forApplicants n lim) (applicantBar src inForce covers exc) := by
  refine ⟨a, ⟨⟨⟨happ.1, hage, hobs⟩, ?_⟩, ⟨⟨hpost, hcov, hdel⟩, hexc⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show n.source.jurisdiction ≠ src.jurisdiction; rw [hn, hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  obtain ⟨e', he', rfl⟩ := List.mem_map.mp he
  exact happ.2 e' he'

/-- Čl. 121 st. 1 reaches the person of `shortSentence`, whether or not the bar is a legal consequence: more than ten years have passed. -/
theorem rehabilitated_short (isConsequence : Bool) : (rehabilitationUnder ⟨isConsequence, true⟩).applies shortSentence.person := by
  refine ⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩
  intro e he
  simp only [rehabilitationUnder, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- Čl. 117 st. 2 reaches every person fined, admonished, given a suspended sentence or freed from punishment who meets the other conditions and has no
security measure. -/
theorem noConsequence_applies {c : Case} (hs : c.sanction.NoConsequence) (hel : c.eligible = true) (hsec : c.securityMeasure = false) :
    noConsequence.applies c := by
  refine ⟨⟨rfl, rfl, hs, hel⟩, ?_⟩
  intro e he
  simp only [noConsequence, noConsequenceUnder, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.false_ne_true (hsec.symm.trans h)

/-- After prison. -/
theorem genuine_short (isConsequence : Bool) {lim : Nat} {src : Source} {inForce : Nat} {covers : Applicant → Prop} {exc : List (Exception Applicant)}
    (canton : String) (hj : src.jurisdiction = .canton canton) (hcov : covers afterShortPrison) (hexc : ∀ e ∈ exc, ¬ e.holds afterShortPrison) :
    GenuineConflict (forApplicants (rehabilitationUnder ⟨isConsequence, true⟩) lim) (applicantBar src inForce covers exc) :=
  genuine_of_applies canton rfl hj afterShortPrison (rehabilitated_short isConsequence)
    (by simp [AgeWithin, afterShortPrison, shortSentence])
    (by simp [noObstacle, Candidate.ObstacleFromSentence, afterShortPrison, shortSentence]) rfl hcov (fun h => Bool.noConfusion h.1) hexc

/-- After a fine paid a year ago. -/
theorem genuine_fined {lim : Nat} (hlim : 25 ≤ lim) {src : Source} {inForce : Nat} {covers : Applicant → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (traffic underInfluence : Bool) (hcov : covers (recent (afterFine .policeEntry) traffic underInfluence)) :
    GenuineConflict (forApplicants noConsequence lim) (applicantBar src inForce covers []) :=
  genuine_of_applies canton rfl hj (recent (afterFine .policeEntry) traffic underInfluence) (noConsequence_applies trivial rfl rfl)
    ⟨by simp [recent], by simpa [recent] using hlim⟩ (fun h => h) rfl hcov (afterFine_not_deleted _) (by simp)

/-- After a suspended sentence, during the probation. -/
theorem genuine_suspended {lim : Nat} (hlim : 25 ≤ lim) {src : Source} {inForce : Nat} {covers : Applicant → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (traffic underInfluence : Bool) (hcov : covers (recent onProbation traffic underInfluence)) :
    GenuineConflict (forApplicants noConsequence lim) (applicantBar src inForce covers []) :=
  genuine_of_applies canton rfl hj (recent onProbation traffic underInfluence) (noConsequence_applies trivial rfl rfl)
    ⟨by simp [recent], by simpa [recent] using hlim⟩ (fun h => h) rfl hcov onProbation_not_deleted (by simp)

/-- If a bar were a mere condition of the post and no legal consequence, čl. 117 st. 2 would not reach it. -/
theorem no_conflict_after_fine_if_not_consequence (b : Bool) (lim : Nat) (m : Norm Applicant Decision) :
    ¬ GenuineConflict (forApplicants (noConsequenceUnder ⟨false, b⟩) lim) m :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.2.1

/-- If the general part did not address conditions set by cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (lim : Nat) (m : Norm Applicant Decision) :
    ¬ GenuineConflict (forApplicants (rehabilitationUnder ⟨b, false⟩) lim) m ∧
      ¬ GenuineConflict (forApplicants (noConsequenceUnder ⟨b, false⟩) lim) m :=
  ⟨fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.1, fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.1⟩

/-- Within ten years after prison the bar is a legal consequence KZ allows: no collision, unless a court ended it. -/
theorem no_collision_within_ten_years {lim : Nat} {src : Source} {inForce : Nat} {covers : Applicant → Prop} {exc : List (Exception Applicant)}
    {a : Applicant} (ht : ∀ t, a.candidate.person.monthsSince = some t → t ≤ 120)
    (hcourt : a.candidate.person.consequenceEndedByCourt = false) :
    ¬ Collide (forApplicants rehabilitation lim) (applicantBar src inForce covers exc) a :=
  fun ⟨hp, hb, _⟩ => hp.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.candidate.person }
    (by simp [forApplicants, rehabilitation, rehabilitationUnder]) ⟨rfl, hp.1.1.2.1, ht, hb.1.2.2, hcourt⟩

/-! ## Hercegovačko-neretvanski kanton -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article := article }

/-- The motive (čl. 47). -/
def baseMotive : OpenTerm Applicant :=
  { term := "kazneno djelo učinjeno iz koristoljublja ili nečasnih pobuda"
    source := cantonalSource "čl. 47"
    decidedBy := "the competent police station in its check of the candidate, on the criminal judgment"
    why := "the law does not say which offences or motives these are" }

/-- HNK čl. 46 tač. f (quoted above). Conditions: a candidate for the police; a final prison sentence. Exception: traffic offences. -/
def cl46 : Norm Applicant Decision :=
  applicantBar (cantonalSource "čl. 46 tač. f") 20071122 sentencedToPrison [trafficExcepted (cantonalSource "čl. 46 tač. f")]

/-- HNK čl. 47 (quoted above). Conditions: a candidate for the police; convicted of an offence for gain or from dishonourable motives, or of endangering traffic
under the influence. -/
def cl47 : Norm Applicant Decision := applicantBar (cantonalSource "čl. 47") 20071122 (Unworthy baseMotive) []

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another offence two
years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. Čl. 46 tač. f bars them; under KZ čl. 119
st. 2 every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (forApplicants rehabilitation 30) cl46 :=
  genuine_short true "Hercegovačko-neretvanski" rfl trivial (by simp [trafficExcepted, afterShortPrison, shortSentence])

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (forApplicants (rehabilitationUnder ⟨false, true⟩) 30) cl46 :=
  genuine_short false "Hercegovačko-neretvanski" rfl trivial (by simp [trafficExcepted, afterShortPrison, shortSentence])

/-- The commoner case: a person of 25, fined for endangering traffic under the influence of alcohol, paid the fine a year ago. The conviction is deleted only
after three years, so čl. 47 bars them; KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict (forApplicants noConsequence 30) cl47 :=
  genuine_fined (by decide) "Hercegovačko-neretvanski" rfl true true ⟨by simp [Convicted, recent, afterFine], .inr ⟨rfl, rfl⟩⟩

/-- The same with a suspended sentence, during the probation. -/
theorem conflict_after_suspended : GenuineConflict (forApplicants noConsequence 30) cl47 :=
  genuine_suspended (by decide) "Hercegovačko-neretvanski" rfl true true ⟨by simp [Convicted, recent, onProbation], .inr ⟨rfl, rfl⟩⟩

/-- A person of 25 fined for theft, if the offence is found to be one 'iz koristoljublja ili nečasnih pobuda'. -/
theorem conflict_after_fine_for_gain (h : Determined [baseMotive] (recent (afterFine .policeEntry) false false)) :
    GenuineConflict (forApplicants noConsequence 30) cl47 :=
  genuine_fined (by decide) "Hercegovačko-neretvanski" rfl false false ⟨by simp [Convicted, recent, afterFine], .inl (h _ (by simp))⟩

end BihLaw.Findings.Bih2183
