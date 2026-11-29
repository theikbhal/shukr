import Foundation

struct Disease: Identifiable, Hashable {
    let part: String
    let name: String
    let local: String      // common Indian name (Hindi / everyday)
    let problem: String    // short: what goes wrong
    var id: String { part + "-" + name }
}

// Format: Body part | Disease | Indian common name | What the problem is
private let raw = """
Brain|Stroke|Lakwa / Paralysis|Blocked or burst brain blood vessel; sudden weakness, speech loss
Brain|Migraine|Aadhashishi|Severe throbbing headache with nausea and light sensitivity
Brain|Epilepsy|Mirgi / Daura|Abnormal electrical activity causing seizures
Brain|Meningitis|Dimagi bukhar|Infection of brain lining; fever, stiff neck
Brain|Alzheimer's / Dementia|Bhoolne ki bimari|Progressive memory and thinking loss
Brain|Parkinson's disease|Kampvaat|Tremor, stiffness and slow movement
Brain|Depression|Avsaad|Long lasting low mood and loss of interest
Brain|Anxiety disorder|Ghabrahat / Chinta rog|Excess worry, racing heart, restlessness
Brain|Brain tumour|Dimag ki ganth|Abnormal growth causing headaches and seizures
Brain|Vertigo|Chakkar aana|Spinning feeling and loss of balance
Eyes|Cataract|Motiyabind|Clouding of eye lens; blurred vision
Eyes|Glaucoma|Kala motia|High eye pressure damages the optic nerve
Eyes|Conjunctivitis|Aankh aana / Red eye|Red, watery, sticky infected eye
Eyes|Diabetic retinopathy|Sugar se aankh ki kharabi|Diabetes damages retina blood vessels
Eyes|Myopia|Paas ki nazar kamzor|Distant objects look blurred
Eyes|Night blindness|Raatondhi|Poor vision in dim light (vitamin A lack)
Eyes|Dry eye|Sookhi aankh|Not enough tears; burning and grittiness
Eyes|Stye|Anjani|Painful lump on the eyelid
Eyes|Macular degeneration|Umra se dhundhli nazar|Central vision loss with age
Ears|Ear infection (otitis media)|Kaan behna / Kaan dard|Pain, fever, pus from the ear
Ears|Tinnitus|Kaan mein ghanti bajna|Ringing or buzzing without outside sound
Ears|Hearing loss|Bahrapan|Reduced ability to hear
Ears|Meniere's disease|Kaan ka chakkar|Vertigo, ringing and fullness in the ear
Ears|Earwax blockage|Kaan ka mail|Wax blocks the ear canal
Nose|Sinusitis|Sinus|Inflamed sinuses; facial pain, blocked nose
Nose|Allergic rhinitis|Naak ki allergy / Jukam|Sneezing and runny nose from allergens
Nose|Nasal polyps|Naak ka maas|Soft growths blocking the nose
Nose|Nosebleed|Nakseer|Bleeding from nose, often dry air or high BP
Throat and Mouth|Tonsillitis|Gala sujna / Tonsil|Swollen painful tonsils with fever
Throat and Mouth|Pharyngitis|Gale ki kharash|Sore, scratchy throat
Throat and Mouth|Laryngitis|Awaaz baithna|Hoarse or lost voice
Throat and Mouth|Oral cancer|Munh ka cancer|Non healing mouth sores, often tobacco related
Throat and Mouth|Tooth decay|Daant ka keeda|Cavities and toothache
Throat and Mouth|Gingivitis|Masoode ki sujan|Swollen bleeding gums
Throat and Mouth|Mouth ulcers|Munh ke chhale|Painful sores inside the mouth
Heart|Heart attack|Dil ka daura|Blocked heart artery; chest pain, sweating
Heart|High blood pressure|High BP / Raktchaap|Silent strain on heart, brain and kidneys
Heart|Heart failure|Dil ki kamzori|Heart cannot pump enough blood
Heart|Angina|Seene ka dard|Chest pain from reduced heart blood flow
Heart|Arrhythmia|Dhadkan ka asantulan|Irregular or too fast or slow heartbeat
Heart|Rheumatic heart disease|Gathiya bukhar se dil|Heart valves damaged after throat infection
Heart|Varicose veins|Nason ka phoolna|Swollen twisted leg veins
Lungs|Asthma|Dama / Saans ki bimari|Narrow airways; wheezing, breathlessness
Lungs|Tuberculosis|TB / Kshay rog|Bacterial lung infection; long cough, weight loss
Lungs|Pneumonia|Nimoniya|Lung infection with fever and cough
Lungs|COPD|Phephdon ki sthayi bimari|Long term airflow blockage, mostly smoking
Lungs|Bronchitis|Khansi / Balgam|Inflamed airways with mucus cough
Lungs|Lung cancer|Phephde ka cancer|Uncontrolled lung cell growth
Lungs|COVID-19|Corona|Viral infection affecting lungs
Lungs|Whooping cough|Kali khansi|Violent coughing fits, mostly in children
Lungs|Sleep apnea|Neend mein saans rukna|Breathing stops briefly during sleep
Stomach and Gut|Gastritis|Pet ki jalan|Inflamed stomach lining
Stomach and Gut|Acid reflux (GERD)|Khatti dakaar / Acidity|Stomach acid rises to the food pipe
Stomach and Gut|Peptic ulcer|Pet ka chhala|Sore in stomach or intestine lining
Stomach and Gut|Diarrhoea|Dast / Patle dast|Loose watery stools, dehydration
Stomach and Gut|Constipation|Kabz|Hard, infrequent stools
Stomach and Gut|Irritable bowel syndrome|Pet ki gadbad|Cramps, bloating, changing stools
Stomach and Gut|Appendicitis|Appendix ka dard|Inflamed appendix; right lower belly pain
Stomach and Gut|Typhoid|Motijhara|Salmonella infection with long fever
Stomach and Gut|Cholera|Haija|Severe watery diarrhoea from dirty water
Stomach and Gut|Piles|Bawaseer|Swollen veins in the anus; pain, bleeding
Stomach and Gut|Amoebiasis|Pechish|Parasite causing bloody loose stools
Stomach and Gut|Hernia|Aant utarna|Gut bulges through weak belly wall
Stomach and Gut|Celiac disease|Gehu se allergy|Gluten damages the small intestine
Liver|Jaundice|Peelia|Yellow eyes and skin; liver or bile problem
Liver|Hepatitis A|Peelia (dooshit paani se)|Liver infection from dirty food or water
Liver|Hepatitis B|Hepatitis B|Blood borne liver infection
Liver|Fatty liver|Jigar par charbi|Fat build up in the liver
Liver|Cirrhosis|Jigar sikudna|Scarred, failing liver
Liver|Gallstones|Pitt ki pathri|Stones in gallbladder; upper belly pain
Kidneys and Bladder|Kidney stones|Gurde ki pathri|Hard deposits causing severe back pain
Kidneys and Bladder|Chronic kidney disease|Gurde ki kharabi|Slow loss of kidney function
Kidneys and Bladder|Urinary tract infection|Peshab mein jalan|Burning, frequent urination
Kidneys and Bladder|Enlarged prostate|Prostate badhna|Weak urine flow in older men
Pancreas and Hormones|Type 2 diabetes|Sugar / Madhumeh|High blood sugar damaging eyes, nerves, kidneys, heart
Pancreas and Hormones|Type 1 diabetes|Bachchon ki sugar|Body cannot make insulin
Pancreas and Hormones|Pancreatitis|Agnashay ki sujan|Inflamed pancreas; severe belly pain
Pancreas and Hormones|Hypothyroidism|Thyroid kam|Slow metabolism, weight gain, tiredness
Pancreas and Hormones|Hyperthyroidism|Thyroid zyada|Fast heartbeat, weight loss, sweating
Pancreas and Hormones|Goitre|Ghegha|Swollen neck gland, often iodine lack
Pancreas and Hormones|PCOS|Ovary mein cyst / PCOS|Irregular periods and hormone imbalance
Pancreas and Hormones|Obesity|Motapa|Excess body fat raising many disease risks
Bones and Joints|Osteoporosis|Haddi ki kamzori|Weak brittle bones
Bones and Joints|Osteoarthritis|Ghutne / Jodon ka dard|Joint cartilage wears away
Bones and Joints|Rheumatoid arthritis|Aamvaat|Immune attack on joints
Bones and Joints|Gout|Gathiya (uric acid)|Uric acid crystals cause painful swollen joint
Bones and Joints|Slipped disc|Kamar ki disc khisakna|Spinal disc presses on nerves
Bones and Joints|Sciatica|Garidhrasi|Pain running from back down the leg
Bones and Joints|Cervical spondylosis|Gardan ka dard|Neck bone and disc wear
Bones and Joints|Frozen shoulder|Jama hua kandha|Stiff painful shoulder
Bones and Joints|Rickets|Sukhandi|Soft bones in children, vitamin D lack
Bones and Joints|Scoliosis|Reedh ki tedhaapan|Sideways curved spine
Muscles|Muscle cramps|Maanspeshi ainthan|Sudden painful muscle tightening
Muscles|Fibromyalgia|Poore sharir ka dard|Widespread pain and fatigue
Muscles|Muscular dystrophy|Maanspeshi ki kamzori|Progressive muscle weakness
Skin|Eczema|Ekzema / Khujli|Dry itchy inflamed skin
Skin|Psoriasis|Soriyasis|Red scaly skin patches
Skin|Scabies|Khujli / Kharish|Mite infection with night itching
Skin|Ringworm|Daad|Fungal circular itchy rash
Skin|Vitiligo|Safed daag|Loss of skin colour in patches
Skin|Leprosy|Kusht rog|Bacterial nerve and skin disease, curable
Skin|Acne|Muhaase|Pimples from blocked skin pores
Skin|Chickenpox|Chechak|Itchy blisters with fever
Skin|Measles|Khasra|Rash, fever, cough; vaccine preventable
Blood|Anaemia|Khoon ki kami|Low haemoglobin; tiredness, pale skin
Blood|Dengue|Dengue bukhar|Mosquito fever; low platelets
Blood|Malaria|Malaria / Jaada bukhar|Mosquito parasite; fever with chills
Blood|Chikungunya|Chikungunya|Mosquito fever with severe joint pain
Blood|Thalassemia|Thalassemia|Inherited faulty haemoglobin
Blood|Sickle cell disease|Sickle cell|Misshapen red cells block blood flow
Blood|Leukaemia|Blood cancer|Cancer of blood forming cells
Blood|HIV / AIDS|HIV / AIDS|Virus that weakens immunity
Nerves|Peripheral neuropathy|Nason ki kharabi / Jhunjhuni|Numbness, tingling, burning in hands and feet
Nerves|Bell's palsy|Chehre ka lakwa|Sudden weakness of one side of face
Nerves|Polio|Poliyo|Virus causing paralysis, vaccine preventable
Nerves|Carpal tunnel syndrome|Kalai ka dard|Wrist nerve pressure; numb fingers
Nerves|Tetanus|Dhanurvaat|Bacterial toxin causing muscle spasm
Reproductive|Breast cancer|Stan ka cancer|Abnormal breast cell growth
Reproductive|Cervical cancer|Garbhashay mukh ka cancer|HPV related, preventable by vaccine and screening
Reproductive|Uterine fibroids|Garbhashay ki ganth|Non cancer growths causing heavy periods
Reproductive|Endometriosis|Endometriosis|Womb tissue grows outside; painful periods
Reproductive|Infertility|Banjhpan|Difficulty conceiving
Reproductive|Prostate cancer|Prostate ka cancer|Cancer of the male gland
Immune System|Allergies|Allergy|Overreaction to dust, food, pollen
Immune System|Lupus|Lupus|Immune attack on many organs
Immune System|Rabies|Rabies / Hydrophobia|Fatal virus from animal bites, preventable by vaccine
"""

let allDiseases: [Disease] = raw.split(separator: "\n").compactMap { line in
    let f = line.split(separator: "|", omittingEmptySubsequences: false)
        .map { String($0).trimmingCharacters(in: .whitespaces) }
    guard f.count == 4 else { return nil }
    return Disease(part: f[0], name: f[1], local: f[2], problem: f[3])
}

let allParts: [String] = Array(Set(allDiseases.map { $0.part })).sorted()

let gratitudeDua = "الحمد لله على نعمة العافية"
let healthDua = "اللَّهُمَّ عَافِنِي فِي بَدَنِي"
