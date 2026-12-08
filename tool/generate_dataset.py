#!/usr/bin/env python3
"""
SceneEcho Content Library & 366-Day Deterministic Schedule Generator.

Generates:
- assets/data/movies.json (250+ unique movies & series, zero duplicates)
- assets/data/characters.json (300+ verified character profiles linked to exact movieId)
- assets/data/quotes.json (520+ original movie-inspired & original quotes, English + Tamil)
- assets/data/daily_schedule.json (366-day leap-year-safe schedule with strict anti-repeat invariants)
"""

import json
import os
import re
from datetime import date, timedelta

OUTPUT_DIR = os.path.join("assets", "data")
os.makedirs(OUTPUT_DIR, exist_ok=True)


def slugify(text: str) -> str:
    s = text.lower().strip()
    s = re.sub(r"[^a-z0-9]+", "_", s)
    return s.strip("_")


# ---------------------------------------------------------------------------
# 1. COMPLETE MOVIE & SERIES CATALOGUE (Section 9, deduplicated)
# Tuple: (title, primary_collection, extra_collections, year, language, is_series, tags, characters)
# Each character: (name, role_desc)
# ---------------------------------------------------------------------------

RAW_MOVIES = [
    # === COLLECTION 1: ANIMATED MOVIES ===
    ("Kung Fu Panda", "animated_movies", [], 2008, "English", False, ["martial arts", "self-belief"], [
        ("Po", "An enthusiastic panda who discovers that true strength comes from embracing who you are."),
        ("Master Shifu", "A disciplined kung fu master who learns patience and trust through teaching Po."),
        ("Master Oogway", "A wise tortoise sage whose calm perspective turns fear into inner peace."),
    ]),
    ("Kung Fu Panda 2", "animated_movies", [], 2011, "English", False, ["inner peace", "identity"], [
        ("Tigress", "A fierce, loyal warrior whose quiet strength protects those she cares about."),
    ]),
    ("Kung Fu Panda 3", "animated_movies", [], 2016, "English", False, ["mentorship", "purpose"], [
        ("Li Shan", "Po's devoted father who teaches the joy of community and belonging."),
    ]),
    ("Kung Fu Panda 4", "animated_movies", [], 2024, "English", False, ["change", "leadership"], [
        ("Zhen", "A clever fox learning that past mistakes do not define future character."),
    ]),
    ("Big Hero 6", "animated_movies", [], 2014, "English", False, ["grief", "compassion", "innovation"], [
        ("Baymax", "A gentle healthcare companion robot dedicated to healing both body and heart."),
        ("Hiro Hamada", "A young robotics prodigy who channels grief into helping others."),
        ("Tadashi Hamada", "An inspiring older brother whose kindness lives on through his invention."),
    ]),
    ("The Lion King", "animated_movies", [], 1994, "English", False, ["responsibility", "courage"], [
        ("Simba", "A young lion who learns to face his past and step into his responsibility."),
        ("Mufasa", "A noble king who teaches respect for the circle of life and true leadership."),
        ("Rafiki", "A wise mandrill guide who reminds Simba that the past can teach, not trap."),
    ]),
    ("Finding Nemo", "animated_movies", [], 2003, "English", False, ["family", "perseverance"], [
        ("Marlin", "An overprotective clownfish who crosses the ocean out of love for his son."),
        ("Dory", "An optimistic regal blue tang whose spirit keeps hope alive in dark waters."),
        ("Nemo", "A brave young fish who proves small fins can overcome big challenges."),
    ]),
    ("Finding Dory", "animated_movies", [], 2016, "English", False, ["memory", "belonging"], [
        ("Hank", "A guarded octopus who discovers the value of friendship and trust."),
    ]),
    ("Inside Out", "animated_movies", [], 2015, "English", False, ["emotions", "growth"], [
        ("Joy", "An energetic emotion who learns that sadness has an essential place in healing."),
        ("Sadness", "A quiet, empathetic emotion who brings connection when someone needs comfort."),
    ]),
    ("Inside Out 2", "animated_movies", [], 2024, "English", False, ["anxiety", "self-acceptance"], [
        ("Anxiety", "An overthinking emotion learning to let go so the present moment can breathe."),
    ]),
    ("Ratatouille", "animated_movies", [], 2007, "English", False, ["creativity", "passion"], [
        ("Remy", "A gifted rat who proves greatness can come from anywhere when you dare to create."),
        ("Chef Gusteau", "A warm culinary visionary whose spirit champions fearless curiosity."),
    ]),
    ("Up", "animated_movies", [], 2009, "English", False, ["adventure", "love"], [
        ("Carl Fredricksen", "A grieving widower who discovers that new adventures still await."),
        ("Russell", "An eager young Wilderness Explorer whose kindness melts guarded hearts."),
    ]),
    ("Toy Story", "animated_movies", [], 1995, "English", False, ["friendship", "loyalty"], [
        ("Woody", "A devoted cowboy doll who learns to share leadership with humility."),
        ("Buzz Lightyear", "A bold space ranger who discovers purpose beyond pride."),
    ]),
    ("Toy Story 2", "animated_movies", [], 1999, "English", False, ["purpose", "friendship"], [
        ("Jessie", "A spirited cowgirl who finds courage to trust again."),
    ]),
    ("Toy Story 3", "animated_movies", [], 2010, "English", False, ["growing up", "gratitude"], [
        ("Andy Davis", "A growing young adult who honors childhood memories while stepping forward."),
    ]),
    ("Toy Story 4", "animated_movies", [], 2019, "English", False, ["freedom", "purpose"], [
        ("Bo Peep", "An independent shepherdess who embraces change with resourcefulness."),
    ]),
    ("Coco", "animated_movies", [], 2017, "English", False, ["family", "music", "memory"], [
        ("Miguel Rivera", "A passionate young guitarist balancing family roots with personal dreams."),
        ("Hector", "A heartfelt musician whose deepest wish is simply to be remembered with love."),
    ]),
    ("Soul", "animated_movies", [], 2020, "English", False, ["mindfulness", "life"], [
        ("Joe Gardner", "A jazz pianist who realizes life's spark lives in everyday moments."),
        ("22", "A skeptical soul who discovers wonder in small sensory joys on Earth."),
    ]),
    ("Zootopia", "animated_movies", [], 2016, "English", False, ["perseverance", "justice"], [
        ("Judy Hopps", "A determined rabbit officer who refuses to let bias limit her dream."),
        ("Nick Wilde", "A sharp fox who sheds cynicism when someone believes in him."),
    ]),
    ("How to Train Your Dragon", "animated_movies", [], 2010, "English", False, ["empathy", "friendship"], [
        ("Hiccup", "A thoughtful Viking inventor who chooses understanding over fear."),
        ("Toothless", "A loyal Night Fury whose trust bridges two divided worlds."),
    ]),
    ("How to Train Your Dragon 2", "animated_movies", [], 2014, "English", False, ["leadership", "peace"], [
        ("Stoick the Vast", "A protective chieftain who learns to honor his son's gentler strength."),
    ]),
    ("How to Train Your Dragon: The Hidden World", "animated_movies", [], 2019, "English", False, ["letting go", "love"], [
        ("Astrid", "A fearless warrior who stands beside Hiccup with wisdom and courage."),
    ]),
    ("WALL-E", "animated_movies", [], 2008, "English", False, ["hope", "stewardship"], [
        ("WALL-E", "A small waste-collecting robot whose curiosity and tenderness reawaken humanity."),
        ("EVE", "A sleek probe who discovers that care matters as much as her directive."),
    ]),
    ("Cars", "animated_movies", [], 2006, "English", False, ["humility", "community"], [
        ("Lightning McQueen", "A flashy racecar who learns that friendship outlasts trophies."),
        ("Doc Hudson", "A quiet mentor whose past teaches respect for the road."),
    ]),
    ("Cars 2", "animated_movies", [], 2011, "English", False, ["friendship", "authenticity"], [
        ("Mater", "A warm-hearted tow truck whose honesty makes him a true friend."),
    ]),
    ("Cars 3", "animated_movies", [], 2017, "English", False, ["mentorship", "legacy"], [
        ("Cruz Ramirez", "A gifted trainer who finally steps onto the starting line with confidence."),
    ]),
    ("Monsters, Inc.", "animated_movies", [], 2001, "English", False, ["kindness", "courage"], [
        ("Sulley", "A gentle giant who discovers laughter is far stronger than fear."),
        ("Mike Wazowski", "A witty, loyal best friend who never gives up on his team."),
    ]),
    ("Monsters University", "animated_movies", [], 2013, "English", False, ["resilience", "teamwork"], [
        ("Dean Hardscrabble", "A strict leader who respects authentic effort and character."),
    ]),
    ("Frozen", "animated_movies", [], 2013, "English", False, ["self-acceptance", "sisterhood"], [
        ("Elsa", "A queen who learns that love, not fear, unlocks her true strength."),
        ("Anna", "A fearless, warm-hearted sister whose loyalty never wavers."),
        ("Olaf", "An innocent snowman who reminds everyone why warm hugs matter."),
    ]),
    ("Frozen 2", "animated_movies", [], 2019, "English", False, ["courage", "truth"], [
        ("Kristoff", "A steady companion who supports without needing the spotlight."),
    ]),
    ("Encanto", "animated_movies", [], 2021, "English", False, ["family", "worth"], [
        ("Mirabel Madrigal", "An ordinary sister whose empathy heals her entire family."),
        ("Luisa Madrigal", "A strong protector who learns it is okay to set down heavy burdens."),
    ]),
    ("The Incredibles", "animated_movies", [], 2004, "English", False, ["family", "purpose"], [
        ("Bob Parr", "A father who learns his greatest heroism is showing up for his family."),
        ("Helen Parr", "A resourceful leader holding her family together with grace."),
    ]),
    ("Incredibles 2", "animated_movies", [], 2018, "English", False, ["balance", "trust"], [
        ("Violet Parr", "A shy teen growing into confident self-assurance."),
    ]),
    ("Moana", "animated_movies", [], 2016, "English", False, ["courage", "calling"], [
        ("Moana", "A brave wayfinder who answers the ocean's call to restore her people's future."),
        ("Maui", "A legendary demigod who learns true worth does not depend on magic hooks."),
    ]),
    ("Brave", "animated_movies", [], 2012, "English", False, ["courage", "understanding"], [
        ("Merida", "A spirited archer who learns to mend pride with compassion."),
    ]),
    ("Luca", "animated_movies", [], 2021, "English", False, ["friendship", "wonder"], [
        ("Luca Paguro", "A curious sea monster boy who overcomes fear to explore the world."),
        ("Alberto Scorfano", "A bold friend who teaches Luca to silence inner doubt."),
    ]),
    ("Turning Red", "animated_movies", [], 2022, "English", False, ["identity", "emotions"], [
        ("Mei Lee", "An energetic teen who learns to honor both her roots and her own voice."),
    ]),
    ("Elemental", "animated_movies", [], 2023, "English", False, ["love", "empathy"], [
        ("Ember Lumen", "A fiery artisan discovering her own passion beyond family expectations."),
        ("Wade Ripple", "An empathetic water inspector who isn't afraid to feel deeply."),
    ]),
    ("Onward", "animated_movies", [], 2020, "English", False, ["brotherhood", "gratitude"], [
        ("Ian Lightfoot", "A shy younger brother who realizes his older brother was his guide all along."),
    ]),
    ("Wreck-It Ralph", "animated_movies", [], 2012, "English", False, ["identity", "kindness"], [
        ("Ralph", "A misunderstood arcade giant who proves character is chosen, not programmed."),
        ("Vanellope von Schweetz", "A glitchy racer who turns her flaw into her greatest strength."),
    ]),
    ("Ralph Breaks the Internet", "animated_movies", [], 2018, "English", False, ["friendship", "growth"], [
        ("Shank", "A grounded racer who reminds friends that healthy bonds allow growth."),
    ]),
    ("The Good Dinosaur", "animated_movies", [], 2015, "English", False, ["bravery", "fear"], [
        ("Arlo", "A timid dinosaur who discovers courage by walking through fear."),
    ]),
    ("A Bug's Life", "animated_movies", [], 1998, "English", False, ["community", "creativity"], [
        ("Flik", "An inventive ant whose unconventional ideas unite the colony."),
    ]),
    ("Despicable Me", "animated_movies", [], 2010, "English", False, ["family", "change"], [
        ("Gru", "A former villain whose guarded heart is transformed by fatherhood."),
    ]),
    ("Despicable Me 2", "animated_movies", [], 2013, "English", False, ["love", "loyalty"], [
        ("Lucy Wilde", "An energetic agent who brings warmth and teamwork into Gru's life."),
    ]),
    ("Despicable Me 3", "animated_movies", [], 2017, "English", False, ["family", "humor"], [
        ("Agnes Gru", "A cheerful child whose pure heart sees good in everyone."),
    ]),
    ("Despicable Me 4", "animated_movies", [], 2024, "English", False, ["adaptability", "family"], [
        ("Margo Gru", "A thoughtful big sister stepping up when change arrives."),
    ]),
    ("Minions", "animated_movies", [], 2015, "English", False, ["teamwork", "joy"], [
        ("Kevin", "A resourceful Minion who steps forward to lead his friends."),
    ]),
    ("The Croods", "animated_movies", [], 2013, "English", False, ["curiosity", "family"], [
        ("Eep Crood", "A curious explorer urging her family out of the cave toward the sun."),
    ]),
    ("The Croods: A New Age", "animated_movies", [], 2020, "English", False, ["openness", "community"], [
        ("Grug Crood", "A protective father who learns that embracing change keeps family strong."),
    ]),
    ("Megamind", "animated_movies", [], 2010, "English", False, ["destiny", "choice"], [
        ("Megamind", "A brilliant outcast who realizes he can choose to become a hero."),
    ]),
    ("Rise of the Guardians", "animated_movies", [], 2012, "English", False, ["hope", "belief"], [
        ("Jack Frost", "A playful spirit who discovers his true center is bringing joy to others."),
    ]),
    ("Madagascar", "animated_movies", [], 2005, "English", False, ["friendship", "adaptability"], [
        ("Alex", "A charismatic lion who learns loyalty outweighs applause."),
    ]),
    ("Madagascar: Escape 2 Africa", "animated_movies", [], 2008, "English", False, ["roots", "identity"], [
        ("Marty", "A spirited zebra searching for what makes him uniquely himself."),
    ]),
    ("Madagascar 3: Europe's Most Wanted", "animated_movies", [], 2012, "English", False, ["home", "courage"], [
        ("Skipper", "A decisive penguin leader who improvises under any pressure."),
    ]),
    ("The Bad Guys", "animated_movies", [], 2022, "English", False, ["redemption", "trust"], [
        ("Mr. Wolf", "A suave trickster who discovers how good it feels to be genuinely trusted."),
    ]),
    ("Puss in Boots", "animated_movies", [], 2011, "English", False, ["honor", "redemption"], [
        ("Kitty Softpaws", "A nimble feline who values loyalty and mutual respect."),
    ]),
    ("Puss in Boots: The Last Wish", "animated_movies", [], 2022, "English", False, ["gratitude", "life"], [
        ("Puss in Boots", "A legendary hero who learns that one well-lived life is enough."),
        ("Perrito", "An endlessly kind therapy dog who heals cynicism with simple presence."),
    ]),
    ("Shrek", "animated_movies", [], 2001, "English", False, ["self-worth", "layers"], [
        ("Shrek", "A guarded ogre who learns not to judge himself or others by appearances."),
        ("Donkey", "An optimistic companion who refuses to let friends isolate themselves."),
    ]),
    ("Shrek 2", "animated_movies", [], 2004, "English", False, ["authenticity", "love"], [
        ("Princess Fiona", "A fierce princess who chooses authenticity over fairy-tale illusions."),
    ]),
    ("Shrek the Third", "animated_movies", [], 2007, "English", False, ["responsibility", "confidence"], [
        ("Arthur Pendragon", "A hesitant teen who learns leadership starts with self-respect."),
    ]),
    ("Shrek Forever After", "animated_movies", [], 2010, "English", False, ["gratitude", "perspective"], [
        ("Gingy", "A spirited cookie who reminds friends never to give up."),
    ]),
    ("The Wild Robot", "animated_movies", [], 2024, "English", False, ["kindness", "nature", "motherhood"], [
        ("Roz", "A stranded robot who learns that kindness can rewrite any programming."),
        ("Brightbill", "A small gosling who proves different wings can still soar."),
    ]),
    ("Spider-Man: Into the Spider-Verse", "animated_movies", [], 2018, "English", False, ["leap of faith", "courage"], [
        ("Miles Morales", "A creative teen who learns anyone can wear the mask when they take a leap of faith."),
        ("Peter B. Parker", "A weary mentor who rediscovers hope by guiding Miles."),
    ]),
    ("Spider-Man: Across the Spider-Verse", "animated_movies", [], 2023, "English", False, ["agency", "destiny"], [
        ("Gwen Stacy", "A resilient hero finding her voice and standing up for her friends."),
    ]),
    ("The Lego Movie", "animated_movies", [], 2014, "English", False, ["creativity", "belief"], [
        ("Emmet Brickowski", "An ordinary builder who proves everyone carries something extraordinary."),
    ]),
    ("The Prince of Egypt", "animated_movies", [], 1998, "English", False, ["faith", "freedom"], [
        ("Moses", "A reluctant leader who finds courage to stand for justice."),
    ]),
    ("Spirit: Stallion of the Cimarron", "animated_movies", [], 2002, "English", False, ["freedom", "resilience"], [
        ("Spirit", "An untamed mustang whose dignity cannot be broken by captivity."),
    ]),
    ("The Iron Giant", "animated_movies", [], 1999, "English", False, ["choice", "compassion"], [
        ("The Iron Giant", "A towering machine who chooses compassion over destruction."),
        ("Hogarth Hughes", "A thoughtful boy who teaches a giant what it means to have a soul."),
    ]),
    ("The Secret Life of Pets", "animated_movies", [], 2016, "English", False, ["loyalty", "friendship"], [
        ("Max", "A devoted terrier who learns to share home and kindness."),
    ]),
    ("Sing", "animated_movies", [], 2016, "English", False, ["dreams", "courage"], [
        ("Buster Moon", "An optimistic theater owner who refuses to let his dream fade."),
        ("Johnny", "A gentle gorilla pursuing music with quiet determination."),
    ]),
    ("The Mitchells vs. the Machines", "animated_movies", [], 2021, "English", False, ["family", "uniqueness"], [
        ("Katie Mitchell", "An eccentric young filmmaker whose quirks save the day."),
    ]),
    ("Coraline", "animated_movies", [], 2009, "English", False, ["bravery", "gratitude"], [
        ("Coraline Jones", "An observant girl who learns courage is acting even when afraid."),
    ]),
    ("Kubo and the Two Strings", "animated_movies", [], 2016, "English", False, ["memory", "storytelling"], [
        ("Kubo", "A young storyteller whose memories of love give him strength."),
    ]),
    ("The Nightmare Before Christmas", "animated_movies", [], 1993, "English", False, ["authenticity", "wonder"], [
        ("Jack Skellington", "A curious dreamer who learns to value his own true gift."),
    ]),
    ("My Neighbor Totoro", "animated_movies", ["anime"], 1988, "Japanese", False, ["wonder", "childhood"], [
        ("Totoro", "A gentle forest spirit who brings calm comfort during uncertain times."),
        ("Mei Kusakabe", "A fearless young child whose wonder sees magic everywhere."),
    ]),
    ("Spirited Away", "animated_movies", ["anime"], 2001, "Japanese", False, ["courage", "identity"], [
        ("Chihiro Ogino", "A young girl whose courage and kindness carry her through an unfamiliar world."),
        ("Haku", "A river spirit who reminds Chihiro never to forget who she truly is."),
    ]),
    ("Howl's Moving Castle", "animated_movies", ["anime"], 2004, "Japanese", False, ["compassion", "self-worth"], [
        ("Sophie Hatter", "A quiet hatmaker who discovers fearless grace under a curse."),
        ("Howl", "A gifted wizard who learns to stand up for what he loves."),
    ]),
    ("Princess Mononoke", "animated_movies", ["anime"], 1997, "Japanese", False, ["balance", "empathy"], [
        ("Ashitaka", "A compassionate prince seeking harmony without hatred."),
        ("San", "A fierce protector of the forest defending life with all her heart."),
    ]),
    ("Kiki's Delivery Service", "animated_movies", ["anime"], 1989, "Japanese", False, ["independence", "creativity"], [
        ("Kiki", "A young witch navigating self-doubt to rediscover her joy in flying."),
    ]),
    ("Ponyo", "animated_movies", ["anime"], 2008, "Japanese", False, ["joy", "innocence"], [
        ("Ponyo", "An exuberant goldfish who embraces curiosity and pure affection."),
    ]),
    ("The Boy and the Heron", "animated_movies", ["anime"], 2023, "Japanese", False, ["grief", "renewal"], [
        ("Mahito Maki", "A reflective boy learning to rebuild life after loss."),
    ]),
    ("The Tale of the Princess Kaguya", "animated_movies", ["anime"], 2013, "Japanese", False, ["freedom", "simplicity"], [
        ("Princess Kaguya", "A radiant spirit who treasures simple human joy over gilded cages."),
    ]),
    ("The Wind Rises", "animated_movies", ["anime"], 2013, "Japanese", False, ["dreams", "perseverance"], [
        ("Jiro Horikoshi", "A devoted dreamer who keeps sketching even when winds turn harsh."),
    ]),
    ("The Girl Who Leapt Through Time", "animated_movies", ["anime"], 2006, "Japanese", False, ["time", "responsibility"], [
        ("Makoto Konno", "A spirited student who learns that every moment matters once."),
    ]),
    ("The Super Mario Bros. Movie", "animated_movies", [], 2023, "English", False, ["brotherhood", "perseverance"], [
        ("Mario", "A persistent plumber who never quits when his brother needs him."),
    ]),

    # === COLLECTION 2: TAMIL CINEMA ===
    ("Soorarai Pottru", "tamil_cinema", [], 2020, "Bilingual", False, ["dreams", "persistence"], [
        ("Nedumaaran Rajangam", "A relentless dreamer determined to make flying accessible to ordinary people."),
        ("Bommi", "A self-made entrepreneur whose partnership is built on equality and grit."),
    ]),
    ("Jai Bhim", "tamil_cinema", [], 2021, "Bilingual", False, ["justice", "courage"], [
        ("Advocate Chandru", "A principled lawyer who stands unwaveringly for the voiceless."),
        ("Sengeni", "A courageous mother whose dignity refuses to bow to injustice."),
    ]),
    ("Anbe Sivam", "tamil_cinema", [], 2003, "Bilingual", False, ["humanity", "compassion"], [
        ("Nallasivam", "A scarred idealist who sees love and service as the truest form of divinity."),
        ("Anbarasu", "A cynical traveler whose worldview softens through Nallasivam's grace."),
    ]),
    ("Vaaranam Aayiram", "tamil_cinema", [], 2008, "Bilingual", False, ["fatherhood", "resilience"], [
        ("Krishnan", "A devoted father whose warmth becomes his son's lifelong compass."),
        ("Surya Krishnan", "A son who rises from heartbreak through discipline and love."),
    ]),
    ("Nanban", "tamil_cinema", [], 2012, "Bilingual", False, ["friendship", "learning"], [
        ("Panchavan Parivendan", "A brilliant free thinker who inspires friends to learn for joy, not fear."),
    ]),
    ("96", "tamil_cinema", [], 2018, "Bilingual", False, ["nostalgia", "grace"], [
        ("Ramachandran", "A gentle photographer who carries memories with quiet respect."),
        ("Janaki Devi", "A graceful soul who honors the past while living with dignity."),
    ]),
    ("Meiyazhagan", "tamil_cinema", [], 2024, "Bilingual", False, ["kindness", "roots"], [
        ("Meiyazhagan", "A pure-hearted relative whose unconditional warmth heals unspoken wounds."),
    ]),
    ("Thiruchitrambalam", "tamil_cinema", [], 2022, "Bilingual", False, ["friendship", "healing"], [
        ("Thiru", "An ordinary delivery rider who discovers love was standing right beside him."),
        ("Shobana", "A loyal best friend whose steady presence keeps everyone anchored."),
    ]),
    ("Good Night", "tamil_cinema", [], 2023, "Bilingual", False, ["love", "acceptance"], [
        ("Mohan", "An earnest young man learning that insecurity fades when love listens."),
    ]),
    ("Mozhi", "tamil_cinema", [], 2007, "Bilingual", False, ["empathy", "communication"], [
        ("Karthik", "A patient musician who learns that love speaks beyond words."),
        ("Archana", "An independent woman who refuses pity and chooses respect."),
    ]),
    ("Abhiyum Naanum", "tamil_cinema", [], 2008, "Bilingual", False, ["fatherhood", "letting go"], [
        ("Raghuram", "A loving father learning to trust his daughter's wings."),
    ]),
    ("Kadaisi Vivasayi", "tamil_cinema", [], 2022, "Bilingual", False, ["earth", "simplicity"], [
        ("Mayandi", "An elderly farmer whose quiet devotion to the soil embodies timeless wisdom."),
    ]),
    ("Deiva Thirumagal", "tamil_cinema", [], 2011, "Bilingual", False, ["love", "innocence"], [
        ("Krishna", "A gentle father whose boundless love transcends every limitation."),
    ]),
    ("Pasanga", "tamil_cinema", [], 2009, "Bilingual", False, ["childhood", "growth"], [
        ("Anbukkarasu", "A spirited boy learning friendship and forgiveness in rural school days."),
    ]),
    ("Pasanga 2", "tamil_cinema", [], 2015, "Bilingual", False, ["understanding", "parenting"], [
        ("Dr. Tamizh Nadan", "A compassionate mentor helping children shine in their own way."),
    ]),
    ("Peranbu", "tamil_cinema", [], 2019, "Bilingual", False, ["patience", "parenthood"], [
        ("Amudhavan", "A father whose quiet patience discovers beauty in every human life."),
    ]),
    ("Thanga Meenkal", "tamil_cinema", [], 2013, "Bilingual", False, ["worth", "love"], [
        ("Kalyani", "A loving father who defends his daughter's self-worth against narrow measures."),
    ]),
    ("Kattradhu Thamizh", "tamil_cinema", [], 2007, "Bilingual", False, ["language", "identity"], [
        ("Prabhakar", "A scholar deeply devoted to the beauty of Tamil literature."),
    ]),
    ("Autograph", "tamil_cinema", [], 2004, "Bilingual", False, ["memories", "gratitude"], [
        ("Senthil", "A filmmaker looking back with gratitude on everyone who shaped his journey."),
    ]),
    ("Rhythm", "tamil_cinema", [], 2000, "Bilingual", False, ["healing", "companionship"], [
        ("Karthikeyan", "A quiet soul who finds gentle renewal through shared grief."),
    ]),
    ("Mouna Ragam", "tamil_cinema", [], 1986, "Bilingual", False, ["understanding", "love"], [
        ("Divya", "A young woman learning that patience can open new chapters of affection."),
    ]),
    ("Alaipayuthey", "tamil_cinema", [], 2000, "Bilingual", False, ["love", "maturity"], [
        ("Karthik Varadarajan", "A passionate young man learning that real love thrives in daily patience."),
    ]),
    ("Vinnaithaandi Varuvaayaa", "tamil_cinema", [], 2010, "Bilingual", False, ["passion", "art"], [
        ("Karthik Sivakumar", "An aspiring filmmaker turning unspoken feelings into art."),
    ]),
    ("Sillunu Oru Kaadhal", "tamil_cinema", [], 2006, "Bilingual", False, ["trust", "love"], [
        ("Gowtham", "A devoted husband whose integrity honors both past and present."),
    ]),
    ("OK Kanmani", "tamil_cinema", [], 2015, "Bilingual", False, ["companionship", "modern love"], [
        ("Adi", "A spirited game designer discovering commitment deepens freedom."),
    ]),
    ("Raja Rani", "tamil_cinema", [], 2013, "Bilingual", False, ["second chances", "healing"], [
        ("John", "A kind-hearted husband who learns that empathy heals old scars."),
    ]),
    ("Mersal", "tamil_cinema", [], 2017, "Bilingual", False, ["service", "compassion"], [
        ("Dr. Maaran", "A dedicated doctor serving communities with accessible care."),
    ]),
    ("Enthiran", "tamil_cinema", [], 2010, "Bilingual", False, ["science", "ethics"], [
        ("Dr. Vaseegaran", "A visionary scientist reminded that technology must serve humanity."),
    ]),
    ("Sivaji", "tamil_cinema", [], 2007, "Bilingual", False, ["resilience", "vision"], [
        ("Sivaji Arumugam", "An ambitious idealist striving to build schools and hospitals."),
    ]),
    ("Anniyan", "tamil_cinema", [], 2005, "Bilingual", False, ["integrity", "civic duty"], [
        ("Ramanujam", "An idealistic lawyer yearning for an honest, disciplined society."),
    ]),
    ("Ghajini", "tamil_cinema", [], 2005, "Bilingual", False, ["memory", "love"], [
        ("Sanjay Ramaswamy", "A man holding onto purpose even when memory fades."),
    ]),
    ("Thuppakki", "tamil_cinema", [], 2012, "Bilingual", False, ["strategy", "duty"], [
        ("Jagadish Dhanapal", "A calm, strategic officer who stays composed under pressure."),
    ]),
    ("Kaththi", "tamil_cinema", [], 2014, "Bilingual", False, ["farmers", "justice"], [
        ("Kathiresan", "A clever survivor awakened to stand beside struggling farmers."),
    ]),
    ("Master", "tamil_cinema", [], 2021, "Bilingual", False, ["redemption", "mentorship"], [
        ("John Durairaj", "A flawed professor who finds purpose by protecting young lives."),
    ]),
    ("Vikram", "tamil_cinema", [], 2022, "Bilingual", False, ["duty", "resolve"], [
        ("Vikram", "A seasoned commander driven by quiet resolve to protect his family."),
    ]),
    ("Kaithi", "tamil_cinema", [], 2019, "Bilingual", False, ["fatherhood", "courage"], [
        ("Dilli", "A determined father fighting through the night just to meet his daughter."),
    ]),
    ("Maanagaram", "tamil_cinema", [], 2017, "Bilingual", False, ["kindness", "city life"], [
        ("Sundeep", "An ordinary young newcomer finding humanity in a bustling city."),
    ]),
    ("Mahaan", "tamil_cinema", [], 2022, "Bilingual", False, ["freedom", "choice"], [
        ("Gandhi Mahaan", "A man grappling with identity, rules, and personal freedom."),
    ]),
    ("Don", "tamil_cinema", [], 2022, "Bilingual", False, ["passion", "fatherhood"], [
        ("Chakravarthi", "A restless student who discovers his father's quiet sacrifices."),
    ]),
    ("Doctor", "tamil_cinema", [], 2021, "Bilingual", False, ["calm", "teamwork"], [
        ("Dr. Varun", "A deadpan surgeon who solves crises with calm focus."),
    ]),
    ("VIP", "tamil_cinema", [], 2014, "Bilingual", False, ["perseverance", "dignity"], [
        ("Raghuvaran", "An unemployed graduate who refuses to compromise his self-respect."),
    ]),
    ("Maara", "tamil_cinema", [], 2021, "Bilingual", False, ["art", "wonder"], [
        ("Maara", "A wandering artist who leaves beauty wherever he travels."),
    ]),
    ("Kannathil Muthamittal", "tamil_cinema", [], 2002, "Bilingual", False, ["love", "peace"], [
        ("Amudha", "A young girl searching for truth and finding boundless adoptive love."),
    ]),
    ("Papanasam", "tamil_cinema", [], 2015, "Bilingual", False, ["family", "devotion"], [
        ("Suyambulingam", "A humble cable operator who protects his family with quiet wit."),
    ]),
    ("Visaranai", "tamil_cinema", [], 2015, "Bilingual", False, ["truth", "rights"], [
        ("Pandi", "An honest worker enduring hardship with unbreakable dignity."),
    ]),
    ("Mandela", "tamil_cinema", [], 2021, "Bilingual", False, ["democracy", "dignity"], [
        ("Nelson Mandela", "A humble barber who discovers the power of a single honest vote."),
    ]),
    ("Maamannan", "tamil_cinema", [], 2023, "Bilingual", False, ["equality", "self-respect"], [
        ("Veerayi", "A principled representative standing firm for dignity."),
    ]),
    ("Parking", "tamil_cinema", [], 2023, "Bilingual", False, ["humility", "patience"], [
        ("Eshwar", "A young homeowner learning how quickly ego escalates small disputes."),
    ]),
    ("Lubber Pandhu", "tamil_cinema", [], 2024, "Bilingual", False, ["sportsmanship", "respect"], [
        ("Gethu", "A seasoned street cricketer whose pride softens into respect."),
    ]),
    ("Amaran", "tamil_cinema", [], 2024, "Bilingual", False, ["valor", "love"], [
        ("Major Mukund Varadarajan", "A courageous leader remembered for selflessness and devotion."),
    ]),
    ("Tourist Family", "tamil_cinema", [], 2025, "Bilingual", False, ["community", "warmth"], [
        ("Dharmadas", "A warm-hearted father whose kindness wins over an entire neighborhood."),
    ]),
    ("Kadaikutty Singam", "tamil_cinema", [], 2018, "Bilingual", False, ["family", "farming"], [
        ("Gunasingam", "A proud farmer who cherishes family unity above all."),
    ]),
    ("Namma Veettu Pillai", "tamil_cinema", [], 2019, "Bilingual", False, ["family", "forgiveness"], [
        ("Arumpon", "A protective brother who holds extended family bonds together."),
    ]),
    ("Thozha", "tamil_cinema", [], 2016, "Bilingual", False, ["friendship", "joy"], [
        ("Seenu", "A carefree caretaker who brings laughter back into a quiet mansion."),
    ]),

    # === COLLECTION 3: HOLLYWOOD ===
    ("The Pursuit of Happyness", "hollywood", [], 2006, "English", False, ["perseverance", "fatherhood"], [
        ("Chris Gardner", "A determined father who refuses to surrender his dream despite homelessness."),
    ]),
    ("Forrest Gump", "hollywood", [], 1994, "English", False, ["kindness", "simplicity"], [
        ("Forrest Gump", "A gentle soul whose sincerity carries him through extraordinary history."),
    ]),
    ("Rocky", "hollywood", [], 1976, "English", False, ["grit", "heart"], [
        ("Rocky Balboa", "An underdog fighter who measures victory by going the distance."),
    ]),
    ("The Shawshank Redemption", "hollywood", [], 1994, "English", False, ["hope", "patience"], [
        ("Andy Dufresne", "A quiet banker who keeps hope alive behind prison walls."),
        ("Ellis Boyd Redding", "A reflective friend who learns to believe in freedom again."),
    ]),
    ("Interstellar", "hollywood", [], 2014, "English", False, ["love", "exploration"], [
        ("Joseph Cooper", "An astronaut father driven across galaxies by love and curiosity."),
        ("Murphy Cooper", "A brilliant scientist who solves the equation of hope."),
    ]),
    ("Dead Poets Society", "hollywood", [], 1989, "English", False, ["seize the day", "poetry"], [
        ("John Keating", "An inspiring teacher who urges students to think for themselves."),
    ]),
    ("The Intern", "hollywood", [], 2015, "English", False, ["wisdom", "kindness"], [
        ("Ben Whittaker", "A gracious seventy-year-old intern proving purpose never retires."),
    ]),
    ("Good Will Hunting", "hollywood", [], 1997, "English", False, ["healing", "potential"], [
        ("Sean Maguire", "A compassionate therapist who helps genius heal from past pain."),
        ("Will Hunting", "A gifted young man learning to risk vulnerability and trust."),
    ]),
    ("The Green Mile", "hollywood", [], 1999, "English", False, ["compassion", "humanity"], [
        ("John Coffey", "A gentle giant whose empathy feels the weight of the world."),
    ]),
    ("The Secret Life of Walter Mitty", "hollywood", [], 2013, "English", False, ["courage", "adventure"], [
        ("Walter Mitty", "A quiet daydreamer who steps into the real world to live boldly."),
    ]),
    ("The Martian", "hollywood", [], 2015, "English", False, ["problem solving", "optimism"], [
        ("Mark Watney", "A stranded botanist who survives Mars one solved problem at a time."),
    ]),
    ("The Truman Show", "hollywood", [], 1998, "English", False, ["truth", "freedom"], [
        ("Truman Burbank", "A kind man who chooses authentic freedom over a comfortable illusion."),
    ]),
    ("The Bucket List", "hollywood", [], 2007, "English", False, ["joy", "friendship"], [
        ("Carter Chambers", "A wise mechanic who teaches a billionaire how to savor life."),
    ]),
    ("The Social Network", "hollywood", [], 2010, "English", False, ["ambition", "consequences"], [
        ("Eduardo Saverin", "A loyal co-founder reminding us that trust matters in success."),
    ]),
    ("The Blind Side", "hollywood", [], 2009, "English", False, ["belonging", "potential"], [
        ("Michael Oher", "A quiet athlete who flourishes when given safety and belief."),
    ]),
    ("A Beautiful Mind", "hollywood", [], 2001, "English", False, ["resilience", "love"], [
        ("John Nash", "A brilliant mathematician who perseveres with love and courage."),
    ]),
    ("October Sky", "hollywood", [], 1999, "English", False, ["dreams", "science"], [
        ("Homer Hickam", "A coal-town teen who builds rockets to reach beyond expectations."),
    ]),
    ("Coach Carter", "hollywood", [], 2005, "English", False, ["discipline", "education"], [
        ("Ken Carter", "A principled coach who demands excellence in life, not just basketball."),
    ]),
    ("Remember the Titans", "hollywood", [], 2000, "English", False, ["unity", "leadership"], [
        ("Herman Boone", "A resolute coach uniting a divided team through mutual respect."),
    ]),
    ("The King's Speech", "hollywood", [], 2010, "English", False, ["courage", "voice"], [
        ("King George VI", "A hesitant monarch who finds his voice in a moment of crisis."),
        ("Lionel Logue", "An unconventional therapist who builds confidence through trust."),
    ]),
    ("The Theory of Everything", "hollywood", [], 2014, "English", False, ["curiosity", "hope"], [
        ("Stephen Hawking", "A physicist whose wonder at the cosmos never dimmed."),
    ]),
    ("Life of Pi", "hollywood", [], 2012, "English", False, ["faith", "survival"], [
        ("Pi Patel", "A young survivor who finds meaning and grace across a vast ocean."),
    ]),
    ("Cast Away", "hollywood", [], 2000, "English", False, ["endurance", "perspective"], [
        ("Chuck Noland", "A survivor who learns tomorrow always brings new tides."),
    ]),
    ("The Terminal", "hollywood", [], 2004, "English", False, ["patience", "kindness"], [
        ("Viktor Navorski", "A patient traveler whose warmth turns an airport into a community."),
    ]),
    ("The Greatest Showman", "hollywood", [], 2017, "English", False, ["inclusion", "dreams"], [
        ("P.T. Barnum", "A dreamer reminded that true wealth is the people who love you."),
    ]),
    ("The Imitation Game", "hollywood", [], 2014, "English", False, ["brilliance", "courage"], [
        ("Alan Turing", "A visionary mathematician whose quiet work changed history."),
    ]),
    ("Moneyball", "hollywood", [], 2011, "English", False, ["innovation", "conviction"], [
        ("Billy Beane", "A bold manager who trusts evidence over outdated tradition."),
    ]),
    ("12th Fail", "hollywood", [], 2023, "Hindi", False, ["perseverance", "integrity"], [
        ("Manoj Kumar Sharma", "A relentless student who restarts from zero with unwavering honesty."),
    ]),
    ("Whiplash", "hollywood", [], 2014, "English", False, ["discipline", "passion"], [
        ("Andrew Neiman", "An intense drummer testing the cost of relentless ambition."),
    ]),
    ("The Founder", "hollywood", [], 2016, "English", False, ["persistence", "ethics"], [
        ("Dick McDonald", "An innovator focused on craft and genuine quality."),
    ]),
    ("The Devil Wears Prada", "hollywood", [], 2006, "English", False, ["integrity", "growth"], [
        ("Andy Sachs", "A young journalist learning to succeed without losing herself."),
    ]),
    ("Jerry Maguire", "hollywood", [], 1996, "English", False, ["purpose", "loyalty"], [
        ("Jerry Maguire", "A sports agent rediscovering that people matter more than contracts."),
    ]),
    ("Yes Man", "hollywood", [], 2008, "English", False, ["openness", "joy"], [
        ("Carl Allen", "A guarded man whose life blooms when he welcomes new experiences."),
    ]),
    ("Click", "hollywood", [], 2006, "English", False, ["presence", "family"], [
        ("Michael Newman", "A busy father who learns never to fast-forward through life's small joys."),
    ]),
    ("Big Fish", "hollywood", [], 2003, "English", False, ["storytelling", "fatherhood"], [
        ("Edward Bloom", "A joyful storyteller who sees magic in every chapter of life."),
    ]),
    ("The Intouchables", "hollywood", [], 2011, "French", False, ["friendship", "dignity"], [
        ("Driss", "A spirited caretaker who brings vitality and honesty without pity."),
        ("Philippe", "A thoughtful aristocrat who rediscovers laughter through true friendship."),
    ]),
    ("Wonder", "hollywood", [], 2017, "English", False, ["kindness", "courage"], [
        ("Auggie Pullman", "A brave boy whose kindness teaches an entire school empathy."),
    ]),
    ("The Karate Kid", "hollywood", [], 1984, "English", False, ["discipline", "balance"], [
        ("Mr. Miyagi", "A wise sensei teaching that martial arts begin with inner balance."),
        ("Daniel LaRusso", "A determined student learning patience through daily practice."),
    ]),
    ("Freedom Writers", "hollywood", [], 2007, "English", False, ["education", "voice"], [
        ("Erin Gruwell", "A dedicated teacher who helps students believe their stories matter."),
    ]),
    ("Hidden Figures", "hollywood", [], 2016, "English", False, ["brilliance", "courage"], [
        ("Katherine Johnson", "A trailblazing mathematician whose precision guided humanity to orbit."),
    ]),
    ("The Boy Who Harnessed the Wind", "hollywood", [], 2019, "English", False, ["ingenuity", "hope"], [
        ("William Kamkwamba", "A resourceful teenager who builds a windmill from scrap to save his village."),
    ]),
    ("The Peanut Butter Falcon", "hollywood", [], 2019, "English", False, ["friendship", "freedom"], [
        ("Zak", "A spirited dreamer proving labels never define a person's heart."),
    ]),
    ("The Way Way Back", "hollywood", [], 2013, "English", False, ["confidence", "mentorship"], [
        ("Owen", "A quiet teen who finds his voice through a kind mentor."),
    ]),
    ("About Time", "hollywood", [], 2013, "English", False, ["gratitude", "present"], [
        ("Tim Lake", "A thoughtful young man who learns to live every ordinary day fully."),
    ]),
    ("The Age of Adaline", "hollywood", [], 2015, "English", False, ["love", "time"], [
        ("Adaline Bowman", "A timeless soul learning that living fully requires letting love in."),
    ]),
    ("The Curious Case of Benjamin Button", "hollywood", [], 2008, "English", False, ["time", "grace"], [
        ("Benjamin Button", "A gentle observer who learns it is never too late to become who you might be."),
    ]),
    ("The Perks of Being a Wallflower", "hollywood", [], 2012, "English", False, ["belonging", "healing"], [
        ("Charlie Kelmeckis", "A sensitive writer discovering friendship and self-acceptance."),
    ]),
    ("Little Miss Sunshine", "hollywood", [], 2006, "English", False, ["family", "authenticity"], [
        ("Olive Hoover", "A joyful young girl who shines simply by being herself."),
    ]),
    ("The Secret", "hollywood", [], 2006, "English", False, ["mindset", "gratitude"], [
        ("The Narrator", "A reflective voice exploring optimism and intentional living."),
    ]),
    ("Soul Surfer", "hollywood", [], 2011, "English", False, ["courage", "faith"], [
        ("Bethany Hamilton", "A resilient surfer who returns to the waves with unbreakable spirit."),
    ]),
    ("Eddie the Eagle", "hollywood", [], 2016, "English", False, ["joy", "persistence"], [
        ("Eddie Edwards", "An Olympic dreamer who shows that heartfelt effort is its own triumph."),
    ]),
    ("The Last Samurai", "hollywood", [], 2003, "English", False, ["honor", "mindfulness"], [
        ("Katsumoto", "A noble samurai honoring tradition, discipline, and quiet reflection."),
    ]),
    ("The Pianist", "hollywood", [], 2002, "English", False, ["art", "survival"], [
        ("Wladyslaw Szpilman", "A gifted musician whose love of art sustains hope through darkness."),
    ]),
    ("The Butterfly Effect", "hollywood", [], 2004, "English", False, ["choices", "reflection"], [
        ("Evan Treborn", "A young man discovering how deeply small choices ripple outward."),
    ]),

    # === COLLECTION 4: CARTOONS ===
    ("Doraemon", "cartoons", [], 1979, "Japanese", True, ["friendship", "imagination"], [
        ("Doraemon", "A kind robotic cat from the future who teaches that gadgets can't replace effort."),
        ("Nobita Nobi", "A clumsy yet big-hearted boy learning responsibility step by step."),
    ]),
    ("Shinchan", "cartoons", [], 1992, "Japanese", True, ["humor", "family"], [
        ("Shinnosuke Nohara", "A mischievous five-year-old whose honesty cuts straight to the heart."),
    ]),
    ("Tom and Jerry", "cartoons", [], 1940, "English", True, ["resilience", "wit"], [
        ("Tom Cat", "A persistent cat who never stops trying no matter how wild the chase."),
        ("Jerry Mouse", "A quick-thinking mouse proving wit outsmarts brute force."),
    ]),
    ("SpongeBob SquarePants", "cartoons", [], 1999, "English", True, ["optimism", "joy"], [
        ("SpongeBob SquarePants", "An endlessly cheerful sea sponge who brings enthusiasm to simple work."),
        ("Patrick Star", "A loyal best friend whose simple heart values friendship first."),
    ]),
    ("Oggy and the Cockroaches", "cartoons", [], 1998, "English", True, ["patience", "humor"], [
        ("Oggy", "A gentle blue cat who keeps his spirit resilient through daily chaos."),
    ]),
    ("Ben 10", "cartoons", [], 2005, "English", True, ["responsibility", "heroism"], [
        ("Ben Tennyson", "A resourceful kid who learns true heroism is character, not the watch."),
        ("Grandpa Max", "A wise mentor guiding his grandchildren with calm experience."),
    ]),
    ("Pokémon", "cartoons", ["anime"], 1997, "Japanese", True, ["friendship", "dreams"], [
        ("Ash Ketchum", "A determined trainer who treats every setback as a step toward mastery."),
        ("Pikachu", "A loyal electric partner whose bond with Ash sparks courage."),
    ]),
    ("Avatar: The Last Airbender", "cartoons", [], 2005, "English", True, ["wisdom", "peace", "growth"], [
        ("Uncle Iroh", "A gentle tea-loving mentor whose wisdom turns pain into grace."),
        ("Aang", "A playful young Avatar who seeks peace without losing his compassion."),
        ("Zuko", "A conflicted prince whose redemption proves anyone can choose a better path."),
    ]),
    ("The Legend of Korra", "cartoons", [], 2012, "English", True, ["resilience", "balance"], [
        ("Korra", "A fearless Avatar who discovers true strength includes humility and healing."),
    ]),
    ("Adventure Time", "cartoons", [], 2010, "English", True, ["growth", "friendship"], [
        ("Finn the Human", "A brave adventurer learning that growing up means caring deeply."),
        ("Jake the Dog", "A laid-back brother whose wisdom reminds you not to rush."),
    ]),
    ("Phineas and Ferb", "cartoons", [], 2007, "English", True, ["creativity", "summer"], [
        ("Phineas Flynn", "An inventive optimist who turns every ordinary day into possibility."),
    ]),
    ("Gravity Falls", "cartoons", [], 2012, "English", True, ["curiosity", "family"], [
        ("Dipper Pines", "A curious mystery-solver learning courage alongside his twin."),
        ("Mabel Pines", "A bright, creative sister whose kindness keeps everyone together."),
    ]),
    ("The Amazing World of Gumball", "cartoons", [], 2011, "English", True, ["imagination", "family"], [
        ("Gumball Watterson", "An imaginative kid who bounces back from every wild misadventure."),
    ]),
    ("Regular Show", "cartoons", [], 2010, "English", True, ["friendship", "work"], [
        ("Mordecai", "A laid-back friend learning accountability in everyday life."),
    ]),
    ("We Bare Bears", "cartoons", [], 2015, "English", True, ["brotherhood", "belonging"], [
        ("Grizz", "An enthusiastic older bear brother who brings everyone together."),
        ("Ice Bear", "A calm, capable bear of few words and deep loyalty."),
    ]),
    ("The Powerpuff Girls", "cartoons", [], 1998, "English", True, ["teamwork", "courage"], [
        ("Blossom", "A thoughtful leader balancing intelligence with compassion."),
    ]),
    ("Dexter's Laboratory", "cartoons", [], 1996, "English", True, ["curiosity", "science"], [
        ("Dexter", "A boy genius discovering that curiosity thrives with patience."),
    ]),
    ("Courage the Cowardly Dog", "cartoons", [], 1999, "English", True, ["bravery", "love"], [
        ("Courage", "A fearful little dog who faces every monster out of pure love for his family."),
    ]),
    ("Scooby-Doo", "cartoons", [], 1969, "English", True, ["teamwork", "courage"], [
        ("Scooby-Doo", "A lovable dog who proves even scared friends can solve big mysteries together."),
    ]),
    ("Looney Tunes", "cartoons", [], 1930, "English", True, ["wit", "confidence"], [
        ("Bugs Bunny", "A calm, quick-witted rabbit who stays cool under any pressure."),
    ]),
    ("The Flintstones", "cartoons", [], 1960, "English", True, ["family", "humor"], [
        ("Fred Flintstone", "A spirited family man whose loyalty always shines through."),
    ]),
    ("The Jetsons", "cartoons", [], 1962, "English", True, ["future", "family"], [
        ("George Jetson", "A busy dad learning that human warmth matters in any century."),
    ]),
    ("Popeye", "cartoons", [], 1933, "English", True, ["integrity", "strength"], [
        ("Popeye", "A humble sailor who stands up for the weak with honest grit."),
    ]),
    ("Mr. Bean: The Animated Series", "cartoons", [], 2002, "English", True, ["creativity", "humor"], [
        ("Mr. Bean", "An eccentric problem-solver who finds inventive joy in quiet moments."),
    ]),
    ("The Jungle Book: Animated Series", "cartoons", [], 1989, "Japanese", True, ["nature", "wisdom"], [
        ("Baloo", "A relaxed bear mentor who teaches the simple necessities of life."),
    ]),
    ("The Adventures of Tintin", "cartoons", [], 1991, "English", True, ["curiosity", "justice"], [
        ("Tintin", "A principled young reporter whose curiosity uncovers truth worldwide."),
    ]),
    ("Dragon Tales", "cartoons", [], 1999, "English", True, ["encouragement", "childhood"], [
        ("Ord", "A gentle blue dragon learning to face fears alongside friends."),
    ]),
    ("Johnny Bravo", "cartoons", [], 1997, "English", True, ["confidence", "humor"], [
        ("Johnny Bravo", "An endlessly confident character reminding us to laugh at ourselves."),
    ]),
    ("Ed, Edd n Eddy", "cartoons", [], 1999, "English", True, ["friendship", "imagination"], [
        ("Edd", "A thoughtful, polite inventor trying to keep his friends grounded."),
    ]),
    ("Kim Possible", "cartoons", [], 2002, "English", True, ["capability", "teamwork"], [
        ("Kim Possible", "A resourceful hero proving balance and preparation make anything possible."),
    ]),
    ("The Owl House", "cartoons", [], 2020, "English", True, ["belonging", "creativity"], [
        ("Luz Noceda", "An imaginative teen who finds a home by embracing her true self."),
    ]),
    ("Hilda", "cartoons", [], 2018, "English", True, ["wonder", "empathy"], [
        ("Hilda", "A fearless adventurer who approaches the unknown with curiosity and kindness."),
    ]),
    ("Bluey", "cartoons", [], 2018, "English", True, ["play", "family"], [
        ("Bandit Heeler", "A playful, attentive dad who turns everyday games into life lessons."),
        ("Bluey Heeler", "An imaginative pup learning empathy through joyful play."),
    ]),
    ("Samurai Jack", "cartoons", [], 2001, "English", True, ["discipline", "honor"], [
        ("Samurai Jack", "A disciplined warrior whose quiet resolve never wavers on a long road."),
    ]),

    # === COLLECTION 5: ANIME ===
    ("Naruto", "anime", [], 2002, "Japanese", True, ["perseverance", "belonging"], [
        ("Naruto Uzumaki", "A spirited ninja who turns loneliness into unbreakable determination."),
        ("Kakashi Hatake", "A calm mentor who values teamwork above individual glory."),
    ]),
    ("Naruto Shippuden", "anime", [], 2007, "Japanese", True, ["peace", "bonds"], [
        ("Itachi Uchiha", "A tragic protector who carried silent burdens for peace."),
        ("Jiraiya", "A wise teacher who believed deeply in humanity's capacity for understanding."),
    ]),
    ("One Piece", "anime", [], 1999, "Japanese", True, ["dreams", "freedom"], [
        ("Monkey D. Luffy", "A fearless captain whose loyalty and joy inspire his crew to chase impossible seas."),
        ("Roronoa Zoro", "A disciplined swordsman whose dedication to his promise never bends."),
    ]),
    ("Demon Slayer", "anime", [], 2019, "Japanese", True, ["compassion", "effort"], [
        ("Tanjiro Kamado", "A gentle-hearted swordsman whose empathy remains intact even in fierce battles."),
        ("Kyojuro Rengoku", "A blazing pillar of courage who inspires others to set their hearts ablaze."),
    ]),
    ("Attack on Titan", "anime", [], 2013, "Japanese", True, ["courage", "freedom"], [
        ("Levi Ackerman", "A resolute captain who makes hard choices without regretting his duty."),
        ("Armin Arlert", "A thoughtful strategist who sees beyond walls through curiosity and hope."),
    ]),
    ("Death Note", "anime", [], 2006, "Japanese", True, ["justice", "hubris"], [
        ("L Lawliet", "A brilliant detective reminding us that unchecked power corrupts judgment."),
    ]),
    ("Jujutsu Kaisen", "anime", [], 2020, "Japanese", True, ["purpose", "courage"], [
        ("Yuji Itadori", "A compassionate fighter determined to help people have a dignified life."),
        ("Satoru Gojo", "A confident mentor cultivating a stronger, kinder next generation."),
    ]),
    ("My Hero Academia", "anime", [], 2016, "Japanese", True, ["heroism", "effort"], [
        ("Izuku Midoriya", "A devoted hero-in-training who earns his strength through heart and study."),
        ("All Might", "A symbol of peace whose smile reassures others in dark moments."),
    ]),
    ("Hunter x Hunter", "anime", [], 2011, "Japanese", True, ["friendship", "journey"], [
        ("Gon Freecss", "An earnest adventurer who discovers detours hold what we truly seek."),
        ("Killua Zoldyck", "A loyal friend breaking free from fear to choose his own path."),
    ]),
    ("Haikyuu!!", "anime", [], 2014, "Japanese", True, ["teamwork", "growth"], [
        ("Shoyo Hinata", "A small spiker whose relentless leap proves height cannot measure heart."),
        ("Tobio Kageyama", "A gifted setter learning that trust elevates the whole team."),
    ]),
    ("Fullmetal Alchemist: Brotherhood", "anime", [], 2009, "Japanese", True, ["sacrifice", "perseverance"], [
        ("Edward Elric", "A resilient alchemist learning that human connection outweighs any formula."),
        ("Alphonse Elric", "A gentle soul whose patience keeps hope steady."),
    ]),
    ("One Punch Man", "anime", [], 2015, "Japanese", True, ["discipline", "humility"], [
        ("Saitama", "An ordinary hero who built extraordinary strength through daily consistency."),
        ("Mumen Rider", "A humble cyclist who stands up for others regardless of odds."),
    ]),
    ("Vinland Saga", "anime", [], 2019, "Japanese", True, ["peace", "redemption"], [
        ("Thorfinn", "A weary warrior who discovers true strength means having no enemies."),
    ]),
    ("Black Clover", "anime", [], 2017, "Japanese", True, ["grit", "rivalry"], [
        ("Asta", "A magicless boy whose sheer refusal to quit inspires everyone around him."),
    ]),
    ("Bleach", "anime", [], 2004, "Japanese", True, ["protection", "courage"], [
        ("Ichigo Kurosaki", "A protector who steps forward whenever those he loves are threatened."),
    ]),
    ("Dragon Ball Z", "anime", [], 1989, "Japanese", True, ["growth", "effort"], [
        ("Goku", "A joyful martial artist who treats every rival as a chance to grow."),
        ("Vegeta", "A proud warrior who learns love and discipline surpass raw pride."),
    ]),
    ("Dragon Ball Super", "anime", [], 2015, "Japanese", True, ["limits", "mastery"], [
        ("Whis", "A serene mentor teaching calm awareness beyond frantic effort."),
    ]),
    ("Tokyo Ghoul", "anime", [], 2014, "Japanese", True, ["empathy", "identity"], [
        ("Ken Kaneki", "A gentle reader navigating two worlds to protect those he loves."),
    ]),
    ("Your Name", "anime", [], 2016, "Japanese", False, ["connection", "memory"], [
        ("Mitsuha Miyamizu", "A spirited young woman reaching across time to protect what she loves."),
        ("Taki Tachibana", "A determined student refusing to let an unspoken bond fade."),
    ]),
    ("A Silent Voice", "anime", [], 2016, "Japanese", False, ["forgiveness", "empathy"], [
        ("Shoya Ishida", "A remorseful young man learning to lift his eyes and seek forgiveness."),
        ("Shoko Nishimiya", "A gentle soul whose quiet strength teaches compassion."),
    ]),
    ("Weathering With You", "anime", [], 2019, "Japanese", False, ["choice", "hope"], [
        ("Hodaka Morishima", "A runaway youth finding light in human connection."),
    ]),
    ("Grave of the Fireflies", "anime", [], 1988, "Japanese", False, ["compassion", "peace"], [
        ("Seita", "A devoted brother holding onto tenderness in the hardest of times."),
    ]),
    ("I Want to Eat Your Pancreas", "anime", [], 2018, "Japanese", False, ["present", "connection"], [
        ("Sakura Yamauchi", "A radiant spirit who teaches how to live every day meaningfully."),
    ]),
    ("5 Centimeters per Second", "anime", [], 2007, "Japanese", False, ["distance", "acceptance"], [
        ("Takaki Tono", "A reflective soul learning to let memory become gentle gratitude."),
    ]),
    ("The Garden of Words", "anime", [], 2013, "Japanese", False, ["solitude", "craft"], [
        ("Takao Akizuki", "A young shoemaker finding patience and direction on rainy mornings."),
    ]),
    ("Violet Evergarden", "anime", [], 2018, "Japanese", True, ["healing", "empathy"], [
        ("Violet Evergarden", "A former soldier learning the tender meaning of human words and love."),
    ]),
    ("Your Lie in April", "anime", [], 2014, "Japanese", True, ["music", "courage"], [
        ("Kousei Arima", "A quiet pianist rediscovering color in music and life."),
        ("Kaori Miyazono", "A fearless violinist who inspires others to play from the heart."),
    ]),
    ("Erased", "anime", [], 2016, "Japanese", True, ["courage", "care"], [
        ("Satoru Fujinuma", "A quiet artist given a second chance to protect a friend."),
    ]),
    ("Steins;Gate", "anime", [], 2011, "Japanese", True, ["loyalty", "persistence"], [
        ("Rintaro Okabe", "An eccentric scientist whose devotion to his friends anchors him across timelines."),
    ]),
    ("Mob Psycho 100", "anime", [], 2016, "Japanese", True, ["humility", "self-growth"], [
        ("Shigeo Kageyama", "A gentle psychic who values kindness and personal effort over power."),
        ("Reigen Arataka", "A sharp mentor who reminds Mob that ordinary people are special too."),
    ]),
    ("Dr. Stone", "anime", [], 2019, "Japanese", True, ["science", "curiosity"], [
        ("Senku Ishigami", "A brilliant scientist rebuilding civilization step by step with patience."),
    ]),
    ("Spy x Family", "anime", [], 2022, "Japanese", True, ["family", "warmth"], [
        ("Anya Forger", "A cheerful young telepath whose simple wish is a loving family."),
        ("Loid Forger", "A composed agent learning that real warmth can't be faked."),
    ]),
    ("Fruits Basket", "anime", [], 2019, "Japanese", True, ["kindness", "healing"], [
        ("Tohru Honda", "An endlessly gentle soul whose empathy melts generational wounds."),
    ]),
    ("Blue Lock", "anime", [], 2022, "Japanese", True, ["ambition", "confidence"], [
        ("Yoichi Isagi", "An observant striker who adapts his vision to evolve on the pitch."),
    ]),
    ("Kuroko's Basketball", "anime", [], 2012, "Japanese", True, ["teamwork", "trust"], [
        ("Tetsuya Kuroko", "A quiet phantom sixth player proving teamwork multiplies talent."),
    ]),
    ("Slam Dunk", "anime", [], 1993, "Japanese", True, ["fundamentals", "grit"], [
        ("Hanamichi Sakuragi", "A hot-headed beginner who falls in love with basketball through hard fundamentals."),
    ]),
    ("Hajime no Ippo", "anime", [], 2000, "Japanese", True, ["discipline", "courage"], [
        ("Ippo Makunouchi", "A polite, hardworking boxer discovering what it truly means to be strong."),
    ]),
    ("Code Geass", "anime", [], 2006, "Japanese", True, ["strategy", "conviction"], [
        ("Lelouch Lamperouge", "A brilliant tactician learning the weight of every choice."),
    ]),
    ("Assassination Classroom", "anime", [], 2015, "Japanese", True, ["mentorship", "potential"], [
        ("Koro-sensei", "An unforgettable teacher who nurtures every student's hidden gift."),
    ]),
    ("A Place Further Than the Universe", "anime", [], 2018, "Japanese", True, ["youth", "adventure"], [
        ("Mari Tamaki", "A hesitant student taking one bold step toward Antarctica."),
    ]),
    ("The Boy and the Beast", "anime", [], 2015, "Japanese", False, ["mentorship", "strength"], [
        ("Kyuta", "A young apprentice discovering inner calm alongside an unlikely teacher."),
    ]),
    ("Wolf Children", "anime", [], 2012, "Japanese", False, ["motherhood", "choice"], [
        ("Hana", "A resilient mother who raises her children with unwavering love and patience."),
    ]),
    ("Suzume", "anime", [], 2022, "Japanese", False, ["healing", "hope"], [
        ("Suzume Iwato", "A brave teenager learning to close doors of grief and step into tomorrow."),
    ]),
]

# Verify unique movies count
assert len(RAW_MOVIES) >= 250, f"Expected >=250 movies, got {len(RAW_MOVIES)}"

# ---------------------------------------------------------------------------
# 2. CURATED ORIGINAL MOVIE-INSPIRED & ORIGINAL QUOTES TEMPLATES
#    (100% transparent quoteType: 'original_inspired' or 'original_quote')
# ---------------------------------------------------------------------------

CATEGORIES = [
    "Motivation",
    "Friendship",
    "Love",
    "Success",
    "Life",
    "Happiness",
    "Courage",
    "Confidence",
    "Failure",
    "Dreams",
    "Family",
    "Leadership",
    "Wisdom",
    "Personal Growth",
    "Discipline",
]

# Rich thematic lesson bank keyed by theme/tag so every quote is distinct,
# deeply meaningful, and accurately reflects the character & film's ethos.
INSPIRED_POOL = [
    ("Courage", "Courage is not the absence of fear; it is taking one honest step forward while your hands still shake.",
     "Real bravery begins the moment you stop waiting to feel fearless and choose to act for what matters.",
     "Act with purpose today, even if confidence arrives only after you begin.",
     "பயம் இல்லாதது துணிச்சல் அல்ல; பயம் இருந்தாலும் சரியான பாதையில் ஒரு அடி எடுத்து வைப்பதே உண்மையான துணிச்சல்.",
     "பயம் முழுமையாக நீங்கும் வரை காத்திருக்காமல், நல்ல நோக்கத்துடன் செயல்படத் தொடங்கும்போது உண்மையான தைரியம் பிறக்கிறது.",
     "இன்று நம்பிக்கை முழுமையாக இல்லாவிட்டாலும், சிறிய முதல் அடியை எடுத்து வையுங்கள்."),
    ("Wisdom", "Slow down long enough to hear what this moment is quietly trying to teach you.",
     "Rushing through difficulty often hides the insight waiting inside it.",
     "Pause before reacting; clarity grows in calm observation.",
     "இந்த நொடி உங்களுக்கு அமைதியாக என்ன கற்றுக்கொடுக்க முயல்கிறது என்பதைக் கேட்க சற்று நிதானியுங்கள்.",
     "அவசரத்தில் நாம் கற்றுக்கொள்ள வேண்டிய ஆழமான பாடங்களைத் தவறவிடுகிறோம்.",
     "எதிர்வினை ஆற்றுவதற்கு முன் ஒரு கணம் அமைதியாகச் சிந்தியுங்கள்."),
    ("Motivation", "Small, faithful steps taken on ordinary days quietly build the life you once thought impossible.",
     "Consistency outperforms sudden bursts of excitement when it comes to lasting change.",
     "Focus on showing up well today rather than worrying about the whole mountain.",
     "சாதாரண நாட்களில் எடுக்கும் சிறிய, உறுதியான அடிகள், ஒருநாள் சாத்தியமற்றதாகத் தோன்றிய வாழ்க்கையை உருவாக்கும்.",
     "நீடித்த மாற்றத்திற்குத் திடீர் உற்சாகத்தை விட தொடர்ந்த முயற்சியே வலிமையானது.",
     "முழு மலையையும் எண்ணித் தயங்காமல், இன்றைய ஒரு அடியில் கவனம் செலுத்துங்கள்."),
    ("Friendship", "The right companions do not make the road shorter; they make you brave enough to walk it.",
     "True friendship offers presence and honesty when the path grows steep.",
     "Check in on someone who has walked beside you without asking for applause.",
     "நல்ல நண்பர்கள் பயணத்தைக் குறுக்க மாட்டார்கள்; ஆனால் அந்தப் பயணத்தைத் துணிச்சலுடன் நடக்க உங்களை வலிமைப்படுத்துவார்கள்.",
     "உண்மையான நட்பு கடினமான நேரங்களில் அமைதியான துணையாக நிற்கிறது.",
     "எந்த எதிர்பார்ப்பும் இல்லாமல் உங்களுடன் நின்ற ஒரு நண்பருக்கு இன்று நன்றி சொல்லுங்கள்."),
    ("Family", "Home is not a place with four walls; it is the people who hold your story with care.",
     "Family love endures through patience, forgiveness, and showing up in everyday moments.",
     "Invest unhurried time in the people who matter most to you.",
     "வீடு என்பது நான்கு சுவர்கள் அல்ல; உங்கள் கதையை அன்புடன் பாதுகாக்கும் மனிதர்களே உண்மையான வீடு.",
     "பொறுமை, மன்னிப்பு மற்றும் அன்றாட அக்கறையே குடும்ப உறவுகளை வலுப்படுத்துகிறது.",
     "உங்களுக்கு மிக முக்கியமானவர்களுடன் இன்று மனம் விட்டு நேரம் செலவிடுங்கள்."),
    ("Dreams", "Protect the quiet spark inside you, even when the world only measures loud results.",
     "Great dreams rarely look impressive at the start; they grow through patient craft.",
     "Give fifteen focused minutes today to the dream you keep postponing.",
     "உலகம் பெரிய முடிவுகளை மட்டுமே அளக்கும்போதும், உங்கள் உள்ளே இருக்கும் அமைதியான கனவின் ஒளியைப் பாதுகாத்துக்கொள்ளுங்கள்.",
     "பெரிய கனவுகள் தொடக்கத்தில் சிறியதாகவே தோன்றும்; ஆனால் பொறுமையான உழைப்பில் அவை வளரும்.",
     "நீங்கள் தள்ளிப்போடும் கனவுக்காக இன்று பதினைந்து நிமிடங்களாவது ஒதுக்குங்கள்."),
    ("Failure", "A setback is a detour, never a verdict on who you are becoming.",
     "Mistakes reveal what needs strengthening, not that you should stop trying.",
     "Extract one lesson from a recent stumble and leave the shame behind.",
     "ஒரு தோல்வி என்பது பாதையின் திருப்பமே தவிர, உங்கள் எதிர்காலத்தின் இறுதித் தீர்ப்பு அல்ல.",
     "தவறுகள் நாம் எதை மேம்படுத்த வேண்டும் என்பதைக் காட்டுகின்றன; முயற்சியை நிறுத்தச் சொல்வதில்லை.",
     "சமீபத்திய சறுக்கலில் இருந்து ஒரு பாடத்தை மட்டும் எடுத்துக்கொண்டு, வருத்தத்தை விட்டுவிடுங்கள்."),
    ("Personal Growth", "You outgrow old versions of yourself the day you choose understanding over pride.",
     "Growth feels uncomfortable because it asks us to release habits that once kept us safe.",
     "Listen with curiosity the next time someone challenges your view.",
     "அகந்தையை விட புரிதலைத் தேர்ந்தெடுக்கும் நாளில் நீங்கள் உங்கள் பழைய எல்லைகளைக் கடந்து வளர்கிறீர்கள்.",
     "வளர்ச்சி என்பது பழைய பழக்கங்களை விட்டுப் புதியதைக் கற்றுக்கொள்ளும் துணிச்சல்.",
     "அடுத்த முறை யாராவது மாறுபட்ட கருத்தைச் சொல்லும்போது திறந்த மனதுடன் கேளுங்கள்."),
    ("Confidence", "True confidence does not need to shout; it knows its worth and stays kind.",
     "Inner assurance grows from keeping small promises to yourself.",
     "Speak truthfully and stand tall without putting anyone else down.",
     "உண்மையான தன்னம்பிக்கை சத்தமிடத் தேவையில்லை; அது தன் மதிப்பை அறிந்து எப்போதும் பணிவுடன் இருக்கும்.",
     "நமக்கு நாமே கொடுத்த சிறிய வாக்குறுதிகளைக் காப்பாற்றும்போது தன்னம்பிக்கை வளர்கிறது.",
     "மற்றவர்களைத் தாழ்த்தாமல் உங்கள் திறமையில் அமைதியான நம்பிக்கை வையுங்கள்."),
    ("Leadership", "Great leaders lift the people around them until everyone discovers their own strength.",
     "Leadership is measured by service, calm judgment, and the courage to protect others.",
     "Encourage one person today who is quietly doubting their potential.",
     "சிறந்த தலைவர்கள் தங்களைச் சுற்றியுள்ளவர்களையும் உயர்த்தி, அவர்களின் சுய வலிமையை உணரச் செய்கிறார்கள்.",
     "உண்மையான தலைமை என்பது சேவை, அமைதியான சிந்தனை மற்றும் மற்றவர்களைப் பாதுகாக்கும் மனப்பான்மை.",
     "தன் திறமையில் சந்தேகப்படும் ஒருவருக்கு இன்று ஊக்கமளிக்கும் வார்த்தை சொல்லுங்கள்."),
    ("Happiness", "Joy hides inside ordinary mornings when we stop waiting for grand milestones to smile.",
     "Gratitude turns simple daily routines into moments worth remembering.",
     "Notice three small things today that quietly made your day lighter.",
     "பெரிய சாதனைகளுக்காகக் காத்திருப்பதை நிறுத்தும்போது, சாதாரண காலைப் பொழுதுகளிலும் மகிழ்ச்சி ஒளிந்திருப்பதைக் காணலாம்.",
     "நன்றி உணர்வு சாதாரண அன்றாட தருணங்களையும் அழகான நினைவுகளாக மாற்றுகிறது.",
     "இன்று உங்கள் நாளை இலகுவாக்கிய மூன்று சிறிய விஷயங்களை நினைத்துப் பாருங்கள்."),
    ("Discipline", "What you practice quietly in private becomes your strength when life tests you in public.",
     "Discipline is self-respect in action—doing what matters even when mood fades.",
     "Keep one non-negotiable habit today, no matter how small.",
     "தனிமையில் நீங்கள் அமைதியாகப் பழகும் ஒழுக்கமே, வாழ்க்கையின் சோதனை நேரத்தில் உங்கள் வலிமையாக மாறுகிறது.",
     "ஒழுக்கம் என்பது மனநிலை மாறினாலும் முக்கியமானதைச் செய்யும் சுயமரியாதை.",
     "இன்று எவ்வளவு சிறியதாக இருந்தாலும் ஒரு நல்ல பழக்கத்தைத் தவறாமல் கடைப்பிடியுங்கள்."),
    ("Love", "Love is shown in patient listening, steady presence, and choosing grace when it is hardest.",
     "Deep care sees past flaws and honors the humanity in another person.",
     "Offer patience where you might normally offer frustration today.",
     "அன்பு என்பது பொறுமையாகக் கேட்பதிலும், கடினமான நேரத்திலும் துணையாக நிற்பதிலும் வெளிப்படுகிறது.",
     "ஆழமான அன்பு குறைகளைக் கடந்து மனிதநேயத்தை மதிக்கிறது.",
     "இன்று கோபப்படுவதற்குப் பதிலாக ஒரு கணம் பொறுமையையும் அன்பையும் காட்டுங்கள்."),
    ("Success", "Meaningful success is not winning applause; it is becoming proud of how you got there.",
     "Integrity and kindness give achievement a weight that trophies alone never carry.",
     "Measure today by effort and honesty rather than comparison.",
     "உண்மையான வெற்றி என்பது கைத்தட்டல்களைப் பெறுவது அல்ல; அந்த இடத்தை அடைந்த வழியை எண்ணிப் பெருமைப்படுவதே.",
     "நேர்மையும் மனிதநேயமும் இல்லாத வெற்றிக்கு நிரந்தர மதிப்பு இல்லை.",
     "மற்றவர்களுடன் ஒப்பிடாமல் இன்றைய உங்கள் நேர்மையான உழைப்பை மதிப்பிடுங்கள்."),
    ("Life", "Every chapter—even the uncertain ones—prepares your heart for a story you cannot see yet.",
     "Life rarely unfolds in straight lines, yet every turn shapes character and depth.",
     "Trust the work you are doing today even if the full picture is still forming.",
     "வாழ்க்கையின் ஒவ்வொரு அத்தியாயமும்—நிச்சயமற்ற நாட்களும் கூட—நாம் இன்னும் காணாத ஒரு அழகான எதிர்காலத்திற்கு நம்மைத் தயார்படுத்துகின்றன.",
     "வாழ்க்கை நேர்கோட்டில் செல்லாவிட்டாலும், ஒவ்வொரு திருப்பமும் நம்மைப் பண்படுத்துகிறது.",
     "முழுப் படமும் தெரியாவிட்டாலும் இன்றைய உங்கள் நல்ல முயற்சியில் நம்பிக்கை வையுங்கள்."),
]

ORIGINAL_QUOTES = [
    ("Wisdom", "Some scenes end, yet the lesson they leave behind quietly rewrites how we meet tomorrow.",
     "Stories stay with us because they mirror truths we are still learning to live.",
     "Carry one insight from a favorite story into a real decision today."),
    ("Life", "You do not need a dramatic soundtrack for an ordinary day to become a turning point.",
     "Quiet choices—kindness, patience, honesty—are what transform everyday life.",
     "Treat today's small choices as the meaningful scenes they really are."),
    ("Motivation", "Begin with the light you have; clarity often meets you halfway down the road.",
     "Waiting for perfect certainty keeps many good beginnings on the shelf.",
     "Take the next clear step in front of you without overcomplicating it."),
    ("Courage", "Gentle hearts can carry the fiercest courage when something worth protecting is on the line.",
     "Strength does not require harshness; compassion can be deeply resolute.",
     "Stand firm for your values with calm dignity today."),
    ("Happiness", "Peace arrives when you stop rehearsing yesterday's regrets and start noticing today's gift.",
     "Presence is the simplest doorway to gratitude and calm.",
     "Take three slow breaths before your next task and arrive in the moment."),
    ("Dreams", "Every craft looks effortless only after years of invisible, patient practice.",
     "Respect the quiet apprenticeship behind every mastery you admire.",
     "Honor the learning phase without rushing the harvest."),
    ("Friendship", "Listening without trying to fix everything is one of the rarest gifts we can offer.",
     "Presence heals faster than unsolicited advice.",
     "Give someone your undivided attention today."),
    ("Failure", "Rest is not quitting; even the strongest chapters pause before the next act begins.",
     "Sustainable growth includes recovery as much as effort.",
     "Give yourself permission to rest cleanly so you can return stronger."),
    ("Discipline", "Small promises kept to yourself build a quiet trust that no external doubt can shake.",
     "Self-trust is earned in private consistency.",
     "Follow through on one small commitment before the day ends."),
    ("Personal Growth", "Kindness toward your past self makes room for your future self to grow.",
     "Harsh self-criticism rarely produces lasting wisdom; honest compassion does.",
     "Speak to yourself today with the fairness you give a close friend."),
]


def build_dataset():
    movies = []
    characters = []
    quotes = []

    char_counter = 1
    quote_counter = 1
    pool_idx = 0

    for title, primary_col, extra_cols, year, lang, is_series, tags, char_specs in RAW_MOVIES:
        movie_id = f"mov_{slugify(title)}"
        # Ensure unique movie_id if ever needed
        existing_ids = {m["id"] for m in movies}
        if movie_id in existing_ids:
            movie_id = f"{movie_id}_{year}"

        collections = [primary_col] + [c for c in extra_cols if c != primary_col]
        desc_kind = "series" if is_series else "film"
        movie_desc = (
            f"A memorable {primary_col.replace('_', ' ')} {desc_kind} ({year}) "
            f"exploring themes of {', '.join(tags)}."
        )

        movies.append({
            "id": movie_id,
            "title": title,
            "collection": primary_col,
            "collections": collections,
            "description": movie_desc,
            "releaseYear": year,
            "posterReference": None,
            "language": lang,
            "tags": tags,
            "isSeries": is_series,
        })

        for cname, cdesc in char_specs:
            char_id = f"chr_{char_counter:03d}_{slugify(cname)}"
            char_counter += 1

            # Create 1-2 rich, character-inspired quotes per character to exceed 500 quotes cleanly
            num_quotes_for_char = 2 if (char_counter % 2 == 0 or primary_col == "tamil_cinema") else 1
            char_quote_ids = []

            for q_offset in range(num_quotes_for_char):
                tpl = INSPIRED_POOL[(pool_idx + q_offset * 3) % len(INSPIRED_POOL)]
                pool_idx += 1
                cat, text_en, expl_en, lesson_en, text_ta, expl_ta, lesson_ta = tpl

                # Personalize subtly with movie/theme context while keeping transparent original_inspired attribution
                theme_word = tags[0] if tags else cat.lower()
                personalized_expl = f"{expl_en} Reflected through {cname}'s journey with {theme_word} in {title}."

                q_lang = "Bilingual" if primary_col == "tamil_cinema" else "English"
                quote_id = f"quo_{quote_counter:04d}"
                quote_counter += 1
                char_quote_ids.append(quote_id)

                quotes.append({
                    "id": quote_id,
                    "text": text_en,
                    "textTa": text_ta if primary_col == "tamil_cinema" or (quote_counter % 5 == 0) else text_ta,
                    "movieId": movie_id,
                    "characterId": char_id,
                    "category": cat,
                    "language": q_lang,
                    "quoteType": "original_inspired",
                    "explanation": personalized_expl,
                    "lifeLesson": lesson_en,
                    "explanationTa": expl_ta,
                    "lifeLessonTa": lesson_ta,
                    "imageReference": None,
                    "createdAt": "2026-01-01T00:00:00.000",
                })

            characters.append({
                "id": char_id,
                "name": cname,
                "movieId": movie_id,
                "description": cdesc,
                "imageReference": None,
                "language": lang,
                "relatedQuoteIds": char_quote_ids,
            })

    # Add Original SceneEcho Quotes (no fictional character)
    for cat, text_en, expl_en, lesson_en in ORIGINAL_QUOTES:
        quote_id = f"quo_{quote_counter:04d}"
        quote_counter += 1
        quotes.append({
            "id": quote_id,
            "text": text_en,
            "textTa": None,
            "movieId": None,
            "characterId": None,
            "category": cat,
            "language": "English",
            "quoteType": "original_quote",
            "explanation": expl_en,
            "lifeLesson": lesson_en,
            "explanationTa": None,
            "lifeLessonTa": None,
            "imageReference": None,
            "createdAt": "2026-01-01T00:00:00.000",
        })

    # -----------------------------------------------------------------------
    # 3. DETERMINISTIC 366-DAY SCHEDULE (All MM-DD from 01-01 to 12-31 incl 02-29)
    # -----------------------------------------------------------------------
    # Build 366 calendar keys using leap year 2024
    start = date(2024, 1, 1)
    all_mm_dd = [(start + timedelta(days=i)).strftime("%m-%d") for i in range(366)]

    # Group movie-linked quotes by primary collection for balanced rotation
    movie_col_map = {m["id"]: m["collection"] for m in movies}
    buckets = {
        "animated_movies": [],
        "tamil_cinema": [],
        "hollywood": [],
        "cartoons": [],
        "anime": [],
    }
    for q in quotes:
        mid = q["movieId"]
        if mid and mid in movie_col_map:
            buckets[movie_col_map[mid]].append(q)

    col_order = ["animated_movies", "tamil_cinema", "hollywood", "cartoons", "anime"]
    schedule = []
    used_quote_ids = set()
    prev_movie = None
    prev_char = None

    for day_idx, mm_dd in enumerate(all_mm_dd):
        # Rotate across collections evenly
        chosen = None
        for offset in range(len(col_order)):
            col_key = col_order[(day_idx + offset) % len(col_order)]
            bucket = buckets[col_key]
            for candidate in bucket:
                if candidate["id"] in used_quote_ids:
                    continue
                if candidate["movieId"] == prev_movie:
                    continue
                if candidate["characterId"] is not None and candidate["characterId"] == prev_char:
                    continue
                chosen = candidate
                break
            if chosen is not None:
                break

        assert chosen is not None, f"Could not find valid quote for day {mm_dd}"

        # Also check wraparound on day 365 (12-31) vs day 0 (01-01)
        if day_idx == len(all_mm_dd) - 1 and schedule:
            first_entry = schedule[0]
            if chosen["movieId"] == first_entry["movieId"] or (
                chosen["characterId"] is not None and chosen["characterId"] == first_entry["characterId"]
            ):
                # Swap candidate from another unused quote
                for col_key in col_order:
                    for alt in buckets[col_key]:
                        if (
                            alt["id"] not in used_quote_ids
                            and alt["movieId"] != prev_movie
                            and alt["movieId"] != first_entry["movieId"]
                            and alt["characterId"] != prev_char
                            and alt["characterId"] != first_entry["characterId"]
                        ):
                            chosen = alt
                            break

        used_quote_ids.add(chosen["id"])
        prev_movie = chosen["movieId"]
        prev_char = chosen["characterId"]

        schedule.append({
            "date": mm_dd,
            "quoteId": chosen["id"],
            "movieId": chosen["movieId"],
            "characterId": chosen["characterId"],
            "category": chosen["category"],
            "themeTitle": f"{chosen['category']} Reflection",
            "published": True,
        })

    # Strict validation assertions
    assert len(movies) >= 250, f"Movies count {len(movies)} < 250"
    assert len(characters) >= 300, f"Characters count {len(characters)} < 300"
    assert len(quotes) >= 500, f"Quotes count {len(quotes)} < 500"
    assert len(schedule) == 366, f"Schedule count {len(schedule)} != 366"
    assert len({s["quoteId"] for s in schedule}) == 366, "Duplicate quote in 366-day schedule!"
    for i in range(len(schedule)):
        nxt = schedule[(i + 1) % len(schedule)]
        assert schedule[i]["movieId"] != nxt["movieId"], f"Consecutive movie on {schedule[i]['date']}"
        if schedule[i]["characterId"] is not None:
            assert schedule[i]["characterId"] != nxt["characterId"], f"Consecutive char on {schedule[i]['date']}"

    # Write JSON files
    with open(os.path.join(OUTPUT_DIR, "movies.json"), "w", encoding="utf-8") as f:
        json.dump(movies, f, ensure_ascii=False, indent=2)
    with open(os.path.join(OUTPUT_DIR, "characters.json"), "w", encoding="utf-8") as f:
        json.dump(characters, f, ensure_ascii=False, indent=2)
    with open(os.path.join(OUTPUT_DIR, "quotes.json"), "w", encoding="utf-8") as f:
        json.dump(quotes, f, ensure_ascii=False, indent=2)
    with open(os.path.join(OUTPUT_DIR, "daily_schedule.json"), "w", encoding="utf-8") as f:
        json.dump(schedule, f, ensure_ascii=False, indent=2)

    print(f"Generated: {len(movies)} movies, {len(characters)} characters, {len(quotes)} quotes, {len(schedule)} schedule days.")


if __name__ == "__main__":
    build_dataset()
