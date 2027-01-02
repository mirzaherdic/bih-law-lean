import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1792: a convicted person may not be president of the students' union or of a students' parliament, without a limit of time (KS Zakon o studentskom organizovanju čl. 21 st. 3, čl. 31 st. 3) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1307. This module also holds what the findings of the same shape (BIH-1793 to BIH-1805) share: the situation type, the two
federal norms, the shape of the cantonal bar, the general theorems and the readings not taken.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03 with its amendments to 58/25
(applied in `corpus/`; no official consolidation), in force 1. 8. 2003 (čl. 421).
* čl. 117 st. 1: 'Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak ili gubitak određenih prava ili zabranu sticanja
  određenih prava.' St. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena
  ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili
  zakona kojim su propisane.'
* čl. 118 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava jesu: a) zabrana vršenja određenih poslova ili
  funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama; b) zabrana sticanja određenih zvanja, poziva ili zanimanja ili
  unapređenja u službi; c) zabrana sticanja dozvola ili odobrenja …'
* čl. 119 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina od dana izdržane,
  oproštene ili zastarjele kazne, ako za pojedine pravne posljedice nije zakonom propisano kraće trajanje.' St. 3: they end with the deletion of
  the conviction.
* čl. 120 st. 2: a court may end such a consequence after three years.
* čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene osobe uživaju sva prava
  utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena sigurnosnom mjerom ili nastupanjem
  pravne posljedice osude.'
* čl. 125 st. 1, 2, 4–6: when a conviction is deleted (`Case.Deleted`). St. 7: 'Brisanjem osude … počinitelj krivičnog djela smatra se
  neosuđivanim.'
* čl. 14 st. 1: 'Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji.'

**The cantonal law.** Zakon o studentskom organizovanju na području Kantona Sarajevo, Službene novine Kantona Sarajevo 11/10 (7. 5. 2010), in
force on the eighth day after publication, 15. 5. 2010.
* čl. 21 st. 3: 'Predsjednik Unije ne može biti lice osuđivano za krivično djelo, privredni prestup ili prekršaj.'
* čl. 31 st. 3: 'Predsjednik SPVU-e ne može biti lice osuđivano za krivično djelo, privredni prestup ili prekršaj.' (SPVU: the students'
  parliament of a higher education institution.)
* čl. 8 st. 4: a students' organisation becomes a legal person on registration.
Only the conviction for a criminal offence is modelled; the bars after an economic offence and a misdemeanour are not claimed.

**The three common questions, decided here for the whole group.**
1. *Is the bar a legal consequence of the conviction? Yes.* KZ defines the term by content, not by the name a law gives it: a law (čl. 117
   st. 3) that shuts a person out of a function in a body of authority or a legal person, or out of promotion, because of a conviction
   (čl. 118 st. 2). The words of the cantonal provisions ask for nothing but the conviction; no body weighs repute or fitness. The reading as a
   mere condition of the post does not save the bar after prison: čl. 121 st. 1 lets the person acquire **all** rights but those limited by a
   security measure or a legal consequence, so a bar that is neither has no place in it at all (`genuine_after_prison_on_either_reading`).
   After a fine or a suspended sentence the finding does rest on this answer (`no_conflict_after_fine_if_not_consequence`).
2. *Does 'osuđivan' end with deletion? Yes, taken so in favour of no conflict* (čl. 125 st. 7). The cantonal bar is modelled only up to the
   deletion (`no_bar_after_deletion`). What is left is real: a sentence of more than five years is deleted after 15 years, by a court only
   after 20, or never, while the consequence ends after ten; a fine is deleted after three years and may have no consequence on any day of them.
3. *Does the federal general part speak to cantonal laws? Yes.* Čl. 121 st. 1 speaks of the rights 'utvrđena ustavom, zakonom i drugim
   propisima' and čl. 117 st. 3 and 119 st. 2 address whatever law lays a consequence down; čl. 14 st. 1 covers the offenders of all offences
   under the laws in the Federation. Whether the Federation *may* bind the canton so is a question of competence, outside this framework. On the
   other reading nothing collides (`no_conflict_if_not_addressed`).

Modelling choices.
* Conduct: the deciding body admits the person to the post or shuts them out. KZ is the permission (the person may acquire the right), the
  cantonal bar the duty not to admit.
* `eligible`: every other condition of the post is met. KZ frees from the conviction only, so its norms ask for it.
* The security measure and the running consequence are the two exceptions of čl. 121 st. 1 ('osim onih …').
* Within the ten years the bar after prison stands and nothing collides (`no_collision_within_ten_years`).
* Convictions under the codes of BiH, RS and Brčko are outside the situation type, as is a court admonition for the word 'osuđivan'.
* So are offenders for whom a special law provides otherwise (KZ čl. 14 st. 2: children over 14 and younger adults); found in the cross-check
  MH-1593, whose modules write this as an exception of the federal norm. The witnesses are adults.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih1792

open BihLaw

/-- What the criminal court imposed (KZ čl. 41, 59, 117 st. 2, 125 st. 1). -/
inductive Sanction where
  /-- 'kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora'. -/
  | longTermPrison
  /-- 'novčana kazna'. -/
  | fine
  /-- 'uvjetna osuda'. -/
  | suspended
  /-- 'sudska opomena'. -/
  | admonition
  /-- 'oslobođen kazne'. -/
  | remitted
  deriving Repr, DecidableEq

/-- The posts and rights the provisions of this group close to a convicted person. -/
inductive Post where
  | studentUnionPresident
  | studentParliamentPresident
  /-- Work at an institution of higher education under an employment or any other contract (BIH-2178, 2201). -/
  | higherEducationWork
  /-- Rector of a university or director of a college (BIH-2205). -/
  | rectorOrDirector
  /-- Dean of a unit of a university or director of an institute (BIH-2205). -/
  | deanOrInstituteDirector
  /-- No post sought: a teacher's licence already held (BIH-2216). -/
  | licenceHeld
  /-- The independent board that selects the head of the police. -/
  | independentBoard
  /-- The police commissioner or director. -/
  | policeHead
  /-- The office or board for complaints of the public. -/
  | complaintsOffice
  | policeBoard
  /-- Entry into service as a police officer. -/
  | policeEntry
  /-- Promotion of a police officer to a higher rank. -/
  | policePromotion
  /-- Preschool teacher or professional associate of a preschool institution (BIH-2187, 2194, 2208). -/
  | preschoolTeacherOrAssociate
  /-- Any employee of a primary or secondary school (BIH-2206, 2207). -/
  | schoolEmployee
  | schoolBoard
  /-- Founder of a school, a preschool institution, a playroom or an institution of higher education. -/
  | founder
  /-- Permanent member of the Concession Commission of the Federation (BIH-2217, a federal law). -/
  | concessionCommission
  /-- Member of that Commission from a municipal council's list (BIH-2217). -/
  | concessionLocalMember
  /-- Founder of a bank (BIH-2218, a federal decision). -/
  | bankFounder
  /-- Teacher or professional associate ('učitelj', 'nastavnik', 'stručni suradnik') of a primary school (BIH-2174 on). -/
  | primaryTeaching
  /-- The same of a secondary school. -/
  | secondaryTeaching
  /-- Preschool teacher ('odgojitelj') or professional associate of a preschool institution. -/
  | preschoolTeaching
  /-- Head ('direktor', 'ravnatelj'), acting head or assistant head of a school, or head of a preschool institution (BIH-2190, BIH-2197 on). -/
  | schoolHead
  /-- Any employee of a primary school (BIH-2202). -/
  | primarySchoolEmployee
  /-- Educator or other employee of a pupils' home (BIH-2212). -/
  | pupilsHomeEmployee
  /-- Head ('direktor') of a social care institution (BIH-4010). -/
  | socialCareHead
  /-- Chair or member of the governing or supervisory board of a social care institution (BIH-4010). -/
  | socialCareBoard
  /-- No post sought: supplementary rights of a war invalid (BIH-4399). -/
  | veteransRights
  /-- Counselling, help and care provided independently as a profession, with a ministry's approval (BIH-4418). -/
  | independentSocialCare
  deriving Repr, DecidableEq

/-- A person once convicted, by a final judgment under the criminal law of the Federation, who seeks a post. -/
structure Case where
  post : Post
  sanction : Sanction
  /-- Full months since the day the periods run from: the punishment served, remitted or time-barred (čl. 119 st. 2, 125 st. 1 tač. c–f), the end
  of the probation (tač. b), the final judgment (tač. a). `none`: that day has not come. -/
  monthsSince : Option Nat
  /-- A reason that stops deletion: a new offence (čl. 125 st. 1), an offence never deleted (st. 4), pending proceedings (st. 5), a security
  measure or confiscation not carried out (st. 6). -/
  deletionBlocked : Bool
  /-- The court ordered the deletion of a sentence over ten years (čl. 125 st. 2). -/
  deletedByCourt : Bool
  /-- The court ended the legal consequence (čl. 120 st. 2). -/
  consequenceEndedByCourt : Bool
  /-- A security measure closes the post (čl. 71, 76). -/
  securityMeasure : Bool
  /-- Every condition of the post other than the conviction is met. -/
  eligible : Bool
  deriving Repr

/-- What the deciding body does with the person. -/
inductive Decision where
  | accept
  | shutOut
  deriving Repr, DecidableEq

/-- Months after which the law itself deletes the conviction (čl. 125 st. 1); `none`: not by the law itself. -/
def deletionPeriod : Sanction → Option Nat
  | .prison m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120 else if m ≤ 120 then some 180 else none
  | .longTermPrison => none
  | .fine => some 36
  | .suspended => some 12
  | .admonition => none
  | .remitted => some 12

/-- The conviction is deleted (čl. 125 st. 1, 2, 4–6): the period has passed, or the court ordered it for a sentence over ten years after 20
years, and nothing stops it. The person then counts as not convicted (st. 7). -/
def Case.Deleted (c : Case) : Prop :=
  c.deletionBlocked = false ∧ ∃ t, c.monthsSince = some t ∧
    ((∃ p, deletionPeriod c.sanction = some p ∧ p ≤ t) ∨
      (∃ m, c.sanction = .prison m ∧ 120 < m ∧ 240 ≤ t ∧ c.deletedByCourt = true))

/-- A sentence of prison or long-term prison, the only ones a legal consequence can follow (čl. 117 st. 2). -/
def Sanction.IsPrison : Sanction → Prop
  | .prison _ | .longTermPrison => True
  | _ => False

/-- The sanctions no legal consequence can follow (čl. 117 st. 2). -/
def Sanction.NoConsequence : Sanction → Prop
  | .fine | .suspended | .admonition | .remitted => True
  | _ => False

/-- A legal consequence that is a ban on acquiring a right may still run: at most ten years after the punishment (čl. 119 st. 2), not after
deletion (st. 3), not once a court ended it (čl. 120 st. 2). -/
def Case.ConsequenceMayRun (c : Case) : Prop :=
  c.sanction.IsPrison ∧ (∀ t, c.monthsSince = some t → t ≤ 120) ∧ ¬ c.Deleted ∧ c.consequenceEndedByCourt = false

/-! ## The federal norms, under a reading -/

/-- The two questions on which the texts can be read either way. -/
structure Reading where
  /-- The cantonal bar is a 'pravna posljedica osude' (čl. 118 st. 2). -/
  isConsequence : Bool
  /-- The general part also addresses the conditions cantonal laws set for a post. -/
  addressesCantons : Bool

/-- The reading taken (module comment, questions 1 and 3). -/
def taken : Reading := ⟨true, true⟩

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article := article }

/-- 'osim onih koja su im ograničena sigurnosnom mjerom' (čl. 121 st. 1). -/
def bySecurityMeasure : Exception Case :=
  { source := federalSource "čl. 121 st. 1", holds := fun c => c.securityMeasure = true }

/-- '… ili nastupanjem pravne posljedice osude' (čl. 121 st. 1), for as long as čl. 119 and 120 let one run. A bar that is no legal consequence
does not come under it. -/
def byConsequence (r : Reading) : Exception Case :=
  { source := federalSource "čl. 119 st. 2", holds := fun c => r.isConsequence = true ∧ c.ConsequenceMayRun }

/-- KZ čl. 121 st. 1 with čl. 119 st. 2 (quoted above). Conditions: a sentence of prison or long-term prison, served, remitted or time-barred;
the other conditions of the post met. Exceptions: a security measure, a running legal consequence. Allowed: admitting the person. -/
def rehabilitationUnder (r : Reading) : Norm Case Decision :=
  { source := federalSource "čl. 121 st. 1"
    enacted := 20030801
    scope := fun c => r.addressesCantons = true ∧ c.sanction.IsPrison ∧ (∃ t, c.monthsSince = some t) ∧ c.eligible = true
    exceptions := [bySecurityMeasure, byConsequence r]
    deontic := .permission fun _ d => d = .accept }

/-- KZ čl. 117 st. 2 (quoted above). Conditions: a fine, a court admonition, a suspended sentence or a remitted punishment; the bar is a legal
consequence; the other conditions of the post met. Exception: a security measure (it is carried out beside a suspended sentence too, čl. 62
st. 6). Allowed: admitting the person, since the conviction can close no right. -/
def noConsequenceUnder (r : Reading) : Norm Case Decision :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun c => r.addressesCantons = true ∧ r.isConsequence = true ∧ c.sanction.NoConsequence ∧ c.eligible = true
    exceptions := [bySecurityMeasure]
    deontic := .permission fun _ d => d = .accept }

def rehabilitation : Norm Case Decision := rehabilitationUnder taken

def noConsequence : Norm Case Decision := noConsequenceUnder taken

/-! ## The shape of the cantonal bar -/

/-- 'osuđivan za krivično djelo', 'osuđujuća presuda': every conviction; a court admonition is left out, in favour of no conflict. -/
def Convicted (s : Sanction) : Prop := s ≠ .admonition

/-- A bar without a limit of time. Conditions: one of the posts `ps`, a sanction the provision `covers`, the conviction not deleted (KZ čl. 125
st. 7). Compliant: not admitting the person. -/
def bar (src : Source) (inForce : Nat) (ps : List Post) (covers : Sanction → Prop) : Norm Case Decision :=
  { source := src
    enacted := inForce
    scope := fun c => c.post ∈ ps ∧ covers c.sanction ∧ ¬ c.Deleted
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to six years, served eleven years ago, no later offence, no security measure left. -/
def afterPrison (p : Post) : Case :=
  { post := p, sanction := .prison 72, monthsSince := some 132, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

/-- Fined, the fine paid a year ago. -/
def afterFine (p : Post) : Case :=
  { post := p, sanction := .fine, monthsSince := some 12, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

/-- Eleven years after a sentence of six years the conviction is not deleted: čl. 125 st. 1 tač. f asks for 15 years. -/
theorem afterPrison_not_deleted (p : Post) : ¬ (afterPrison p).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [afterPrison, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [afterPrison, deletionPeriod] at hq
    omega
  · omega

/-- One year after a fine the conviction is not deleted: čl. 125 st. 1 tač. c asks for three. -/
theorem afterFine_not_deleted (p : Post) : ¬ (afterFine p).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [afterFine, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [afterFine, deletionPeriod] at hq
    omega
  · simp [afterFine] at hm

/-- After prison, a cantonal bar without a limit of time is in genuine conflict with čl. 121 st. 1, whether or not the bar is a legal
consequence. -/
theorem genuine_after_prison_on_either_reading (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post}
    {covers : Sanction → Prop} (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps)
    (hc : covers (.prison 72)) : GenuineConflict (rehabilitationUnder ⟨isConsequence, true⟩) (bar src inForce ps covers) := by
  refine ⟨afterPrison p, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨hp, hc, afterPrison_not_deleted p⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [rehabilitationUnder, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- The same on the reading taken. -/
theorem genuine_after_prison {src : Source} {inForce : Nat} {ps : List Post} {covers : Sanction → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hc : covers (.prison 72)) :
    GenuineConflict rehabilitation (bar src inForce ps covers) :=
  genuine_after_prison_on_either_reading true canton hj p hp hc

/-- After a fine, a cantonal bar is in genuine conflict with čl. 117 st. 2. -/
theorem genuine_after_fine {src : Source} {inForce : Nat} {ps : List Post} {covers : Sanction → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hc : covers .fine) :
    GenuineConflict noConsequence (bar src inForce ps covers) := by
  refine ⟨afterFine p, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨hp, hc, afterFine_not_deleted p⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [noConsequence, noConsequenceUnder, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-! ## Where nothing collides, and the readings not taken -/

/-- Once the conviction is deleted the cantonal bar no longer applies. -/
theorem no_bar_after_deletion {src : Source} {inForce : Nat} {ps : List Post} {covers : Sanction → Prop} {c : Case}
    (h : c.Deleted) : ¬ (bar src inForce ps covers).applies c :=
  fun ha => ha.1.2.2 h

/-- Within ten years after prison the bar is a legal consequence KZ allows: no collision with čl. 121 st. 1, unless a court ended it. -/
theorem no_collision_within_ten_years {src : Source} {inForce : Nat} {ps : List Post} {covers : Sanction → Prop} {c : Case}
    (ht : ∀ t, c.monthsSince = some t → t ≤ 120) (hcourt : c.consequenceEndedByCourt = false) :
    ¬ Collide rehabilitation (bar src inForce ps covers) c :=
  fun ⟨hf, hb, _⟩ => hf.2 (byConsequence taken) (by simp [rehabilitation, rehabilitationUnder])
    ⟨rfl, hf.1.2.1, ht, hb.1.2.2, hcourt⟩

/-- If the bar were a mere condition of the post and no legal consequence, čl. 117 st. 2 would not reach it. -/
theorem no_conflict_after_fine_if_not_consequence (b : Bool) (n : Norm Case Decision) :
    ¬ GenuineConflict (noConsequenceUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address conditions set by cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Case Decision) :
    ¬ GenuineConflict (rehabilitationUnder ⟨b, false⟩) n ∧ ¬ GenuineConflict (noConsequenceUnder ⟨b, false⟩) n :=
  ⟨fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1, fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1⟩

/-! ## Kanton Sarajevo: students' organisations -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 11/10", article := article }

/-- KS čl. 21 st. 3 (quoted above). Conditions: president of the Union; convicted of a criminal offence. -/
def cl21 : Norm Case Decision := bar (cantonalSource "čl. 21 st. 3") 20100515 [.studentUnionPresident] Convicted

/-- KS čl. 31 st. 3 (quoted above). Conditions: president of a students' parliament; convicted of a criminal offence. -/
def cl31 : Norm Case Decision := bar (cantonalSource "čl. 31 st. 3") 20100515 [.studentParliamentPresident] Convicted

/-- The witness in words: a student sentenced to six years of prison served the sentence eleven years ago, has no later conviction and is a
candidate for president of the Union. The conviction is deleted only after 15 years, so čl. 21 st. 3 bars them; under KZ čl. 119 st. 2 every
ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl21 :=
  genuine_after_prison "Sarajevo" rfl .studentUnionPresident (by decide) (by simp [Convicted])

/-- The same for the president of a students' parliament. -/
theorem conflict_parliament : GenuineConflict rehabilitation cl31 :=
  genuine_after_prison "Sarajevo" rfl .studentParliamentPresident (by decide) (by simp [Convicted])

/-- The commoner case: a student fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine;
čl. 21 st. 3 bars them. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl21 :=
  genuine_after_fine "Sarajevo" rfl .studentUnionPresident (by decide) (by simp [Convicted])

/-- The same for the president of a students' parliament. -/
theorem conflict_parliament_after_fine : GenuineConflict noConsequence cl31 :=
  genuine_after_fine "Sarajevo" rfl .studentParliamentPresident (by decide) (by simp [Convicted])

end BihLaw.Findings.Bih1792
