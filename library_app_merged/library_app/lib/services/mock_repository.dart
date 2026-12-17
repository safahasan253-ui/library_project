import '../models/library_models.dart';
import 'catalog_repository.dart';

String _cover(String isbn) => 'https://covers.openlibrary.org/b/isbn/$isbn-L.jpg?default=false';

/// Short helper for the demo catalog below (empty isbn = no cover picture).
Book _b(int id, String title, String author, int categoryId, int quantity, double price,
        String isbn, String description) =>
    Book(
      id: id,
      title: title,
      author: author,
      categoryId: categoryId,
      quantity: quantity,
      price: price,
      description: description,
      coverUrl: isbn.isEmpty ? null : _cover(isbn),
    );

/// In-memory fake backend so the UI runs without Laravel.
/// Covers load from Open Library; if one fails, a generated cover is shown.
class MockCatalogRepository implements CatalogRepository {
  final List<BookCategory> _cats = const [
    BookCategory(id: 1, name: "Mystery"),
    BookCategory(id: 2, name: "Historical Fiction"),
    BookCategory(id: 3, name: "Adventure"),
    BookCategory(id: 4, name: "Fantasy"),
    BookCategory(id: 5, name: "Meditation"),
    BookCategory(id: 6, name: "Biography"),
    BookCategory(id: 7, name: "Science Fiction"),
    BookCategory(id: 8, name: "Horror"),
    BookCategory(id: 9, name: "Poetry"),
    BookCategory(id: 10, name: "Self Help"),
  ];

  final List<Book> _books = [
    _b(1, "Verity", "Colleen Hoover", 1, 5, 14.99, "9781538724736",
        "A struggling writer is hired to finish a bestselling author's series and finds a hidden manuscript that changes everything."),
    _b(2, "The Kite Runner", "Khaled Hosseini", 2, 2, 10.99, "9781594631931",
        "Friendship, betrayal and redemption against decades of change in Afghanistan."),
    _b(3, "The Alchemist", "Paulo Coelho", 3, 4, 9.99, "9780062315007",
        "A shepherd travels in search of treasure and learns to follow his personal calling."),
    _b(4, "The Hobbit", "J.R.R. Tolkien", 4, 5, 11.0, "9780547928227",
        "A quiet hobbit is swept into a quest to reclaim a treasure guarded by a dragon."),
    _b(5, "Ikigai", "Hector Garcia & Francesc Miralles", 5, 3, 12.0, "9780143130727",
        "A gentle guide to finding purpose and a long, happy life."),
    _b(6, "Steve Jobs", "Walter Isaacson", 6, 1, 17.0, "9781451648539",
        "The authorized biography of the Apple co-founder, based on dozens of interviews."),
    _b(7, "Dune", "Frank Herbert", 7, 3, 15.0, "9780441172719",
        "A young heir is thrown into a struggle for control of the desert planet that produces the universe's most precious resource."),
    _b(8, "The Shining", "Stephen King", 8, 3, 13.5, "9780307743657",
        "A family winters in an isolated hotel, and the hotel has other plans."),
    _b(9, "Milk and Honey", "Rupi Kaur", 9, 5, 11.0, "9781449474256",
        "Poems about love, loss, trauma and healing."),
    _b(10, "Atomic Habits", "James Clear", 10, 6, 15.0, "9780735211292",
        "A practical system for building good habits and breaking bad ones."),
    _b(11, "The Silent Patient", "Alex Michaelides", 1, 6, 12.99, "9781250301697",
        "A famous painter stops speaking after a shocking crime, and a therapist is determined to find out why."),
    _b(12, "All the Light We Cannot See", "Anthony Doerr", 2, 3, 15.5, "9781501173219",
        "A blind French girl and a German boy with a gift for radios, on a collision course in occupied France."),
    _b(13, "Life of Pi", "Yann Martel", 3, 4, 11.5, "9780156027328",
        "A boy survives a shipwreck and shares a lifeboat with a Bengal tiger."),
    _b(14, "Harry Potter and the Sorcerer's Stone", "J.K. Rowling", 4, 7, 10.99, "9780590353427",
        "A boy discovers on his eleventh birthday that he is a wizard."),
    _b(15, "The Power of Now", "Eckhart Tolle", 5, 3, 12.0, "9781577314806",
        "A guide to living in the present moment."),
    _b(16, "Becoming", "Michelle Obama", 6, 3, 16.5, "9781524763138",
        "The memoir of the former First Lady, from Chicago's South Side to the White House."),
    _b(17, "Ender's Game", "Orson Scott Card", 7, 4, 10.99, "9780812550702",
        "A gifted child is trained at Battle School to fight an alien enemy."),
    _b(18, "Dracula", "Bram Stoker", 8, 4, 8.5, "9780141439846",
        "The classic tale of the vampire count and the people who hunt him."),
    _b(19, "The Sun and Her Flowers", "Rupi Kaur", 9, 4, 12.0, "9781449486791",
        "A collection about growth, rooting and rising."),
    _b(20, "The 7 Habits of Highly Effective People", "Stephen R. Covey", 10, 3, 15.0, "9781982137274",
        "Seven principles for personal and professional effectiveness."),
    _b(21, "Gone Girl", "Gillian Flynn", 1, 4, 13.99, "9780307588371",
        "On the morning of their anniversary a wife vanishes, and suspicion falls on her husband."),
    _b(22, "The Book Thief", "Markus Zusak", 2, 4, 11.99, "9780375842207",
        "Narrated by Death: a girl who steals books in Nazi Germany."),
    _b(23, "Into the Wild", "Jon Krakauer", 3, 3, 10.99, "9780385486804",
        "The true story of a young man who walked alone into the Alaskan wilderness."),
    _b(24, "The Fellowship of the Ring", "J.R.R. Tolkien", 4, 3, 12.99, "9780547928210",
        "A small group sets out to destroy a ring that could end the world."),
    _b(25, "Wherever You Go, There You Are", "Jon Kabat-Zinn", 5, 2, 11.5, "9781401307783",
        "An introduction to mindfulness in everyday life."),
    _b(26, "Educated", "Tara Westover", 6, 4, 14.0, "9780399590504",
        "A woman raised off the grid teaches herself enough to reach university."),
    _b(27, "Neuromancer", "William Gibson", 7, 2, 11.5, "9780441569595",
        "A washed-up hacker is hired for one last job in cyberspace."),
    _b(28, "Frankenstein", "Mary Shelley", 8, 5, 7.99, "9780141439471",
        "A scientist creates life and then runs from what he has made."),
    _b(29, "The Prophet", "Kahlil Gibran", 9, 4, 9.5, "9780394404288",
        "Poetic essays on love, work, joy and sorrow."),
    _b(30, "How to Win Friends and Influence People", "Dale Carnegie", 10, 4, 12.0, "9781439167342",
        "Timeless advice on getting along with people."),
    _b(31, "The Girl with the Dragon Tattoo", "Stieg Larsson", 1, 3, 12.5, "9780307454546",
        "A disgraced journalist and a brilliant hacker dig into a decades-old disappearance."),
    _b(32, "The Pillars of the Earth", "Ken Follett", 2, 2, 16.99, "9780451225245",
        "Ambition, rivalry and love around the building of a cathedral in twelfth-century England."),
    _b(33, "The Count of Monte Cristo", "Alexandre Dumas", 3, 2, 13.0, "9780140449266",
        "Wrongly imprisoned, Edmond Dantes escapes and plans an elaborate revenge."),
    _b(34, "A Game of Thrones", "George R.R. Martin", 4, 2, 14.99, "9780553593716",
        "Noble families fight for the Iron Throne while an older threat wakes in the north."),
    _b(35, "The Miracle of Mindfulness", "Thich Nhat Hanh", 5, 4, 9.99, "9780807012399",
        "Simple practices for staying present, from a Zen master."),
    _b(36, "Long Walk to Freedom", "Nelson Mandela", 6, 2, 15.0, "9780316548182",
        "The autobiography of Nelson Mandela."),
    _b(37, "The Martian", "Andy Weir", 7, 5, 13.0, "9780553418026",
        "An astronaut stranded on Mars must science his way home."),
    _b(38, "It", "Stephen King", 8, 2, 16.99, "9781501142970",
        "Seven children face a shape-shifting evil that returns every 27 years."),
    _b(39, "The Essential Rumi", "Rumi, trans. Coleman Barks", 9, 3, 14.0, "9780062509598",
        "A collection of the great Persian mystic's poems."),
    _b(40, "The Subtle Art of Not Giving a F*ck", "Mark Manson", 10, 3, 14.0, "9780062457714",
        "A counterintuitive approach to living a good life."),
    _b(41, "Murder on the Orient Express", "Agatha Christie", 1, 5, 9.99, "9780062693662",
        "A snowbound train, a locked carriage and twelve suspects for Hercule Poirot."),
    _b(42, "Wolf Hall", "Hilary Mantel", 2, 2, 14.0, "9780312429980",
        "The rise of Thomas Cromwell in the court of Henry VIII."),
    _b(43, "The Call of the Wild", "Jack London", 3, 6, 6.5, "9780486264721",
        "A sled dog is thrown into the harsh Yukon during the Gold Rush."),
    _b(44, "The Name of the Wind", "Patrick Rothfuss", 4, 3, 13.5, "9780756404741",
        "The story of a legendary wizard, told in his own words."),
    _b(45, "Man's Search for Meaning", "Viktor E. Frankl", 5, 3, 10.0, "9780807014295",
        "A psychiatrist's reflections on finding purpose, shaped by his time in concentration camps."),
    _b(46, "Einstein: His Life and Universe", "Walter Isaacson", 6, 1, 16.0, "9780743264747",
        "A biography of the scientist who changed our view of space and time."),
    _b(47, "1984", "George Orwell", 7, 6, 9.5, "9780451524935",
        "A man tries to think freely in a society watched at every moment."),
    _b(48, "Pet Sematary", "Stephen King", 8, 0, 12.99, "9781501156700",
        "Sometimes dead is better."),
    _b(49, "Where the Sidewalk Ends", "Shel Silverstein", 9, 6, 13.0, "9780060572341",
        "Playful poems and drawings for all ages."),
    _b(50, "Think and Grow Rich", "Napoleon Hill", 10, 3, 10.0, "9781585424337",
        "A classic on the mindset behind success."),
    _b(51, "And Then There Were None", "Agatha Christie", 1, 2, 9.5, "9780062073488",
        "Ten strangers are invited to an island and killed one by one."),
    _b(52, "The Nightingale", "Kristin Hannah", 2, 5, 13.5, "9781250080400",
        "Two sisters in occupied France find different ways to resist."),
    _b(53, "Wild", "Cheryl Strayed", 3, 3, 12.99, "9780307476074",
        "A woman hikes the Pacific Crest Trail alone to rebuild her life."),
    _b(54, "Mistborn: The Final Empire", "Brandon Sanderson", 4, 0, 13.0, "9780765311788",
        "A street thief discovers she can use metals to gain magical powers."),
    _b(55, "Peace Is Every Step", "Thich Nhat Hanh", 5, 3, 10.5, "9780553351392",
        "Bringing mindfulness into walking, breathing and daily work."),
    _b(56, "Born a Crime", "Trevor Noah", 6, 5, 13.5, "9780399588174",
        "Stories from a childhood in South Africa under apartheid."),
    _b(57, "Foundation", "Isaac Asimov", 7, 3, 11.0, "9780553293357",
        "A mathematician plans to shorten the dark age after the fall of a galactic empire."),
    _b(58, "The Exorcist", "William Peter Blatty", 8, 2, 12.0, "9780061007224",
        "A mother turns to two priests when her young daughter's behavior becomes terrifying."),
    _b(59, "Ariel", "Sylvia Plath", 9, 2, 12.5, "9780060732608",
        "Intense, unforgettable poems written in the last months of her life."),
    _b(60, "Mindset", "Carol S. Dweck", 10, 4, 13.0, "9780345472328",
        "How believing you can grow changes what you can achieve."),
    _b(61, "The Da Vinci Code", "Dan Brown", 1, 0, 11.99, "9780307474278",
        "A murder in the Louvre leads a symbologist through hidden codes and secret societies."),
    _b(62, "Memoirs of a Geisha", "Arthur Golden", 2, 1, 12.0, "9780679781585",
        "A fisherman's daughter is sold into a geisha house in pre-war Kyoto."),
    _b(63, "Jurassic Park", "Michael Crichton", 3, 4, 12.0, "9780345538987",
        "A theme park of cloned dinosaurs, and a weekend that goes terribly wrong."),
    _b(64, "The Lion, the Witch and the Wardrobe", "C.S. Lewis", 4, 5, 8.99, "9780064471046",
        "Four children step through a wardrobe and into the land of Narnia."),
    _b(65, "The Untethered Soul", "Michael A. Singer", 5, 2, 13.0, "9781572245372",
        "A journey beyond the constant chatter of your own mind."),
    _b(66, "The Diary of a Young Girl", "Anne Frank", 6, 4, 8.5, "9780553296983",
        "The diary of a Jewish girl hiding in Amsterdam during the war."),
    _b(67, "Brave New World", "Aldous Huxley", 7, 3, 10.5, "9780060850524",
        "A world of engineered happiness, and one man who refuses it."),
    _b(68, "Bird Box", "Josh Malerman", 8, 3, 11.5, "9780062259665",
        "To survive an unseen threat, a mother and her children must stay blindfolded."),
    _b(69, "Citizen: An American Lyric", "Claudia Rankine", 9, 2, 16.0, "9781555976903",
        "Poems on race, daily life and belonging."),
    _b(70, "The Four Agreements", "Don Miguel Ruiz", 10, 5, 10.5, "9781878424310",
        "A practical guide to personal freedom."),
    _b(71, "Big Little Lies", "Liane Moriarty", 1, 3, 12.0, "9780425274866",
        "Three mothers, a school trivia night and a death nobody saw coming."),
    _b(72, "The Help", "Kathryn Stockett", 2, 3, 12.5, "9780425232200",
        "Black maids and a young writer in 1960s Mississippi share their stories."),
    _b(73, "Treasure Island", "Robert Louis Stevenson", 3, 5, 7.5, "9780141321004",
        "A boy, a treasure map and a one-legged pirate named Long John Silver."),
    _b(74, "The Way of Kings", "Brandon Sanderson", 4, 2, 15.99, "9780765326355",
        "War, magic and ancient oaths on a storm-battered world."),
    _b(75, "Waking Up", "Sam Harris", 5, 2, 14.5, "9781451636017",
        "A guide to spirituality without religion."),
    _b(76, "I Am Malala", "Malala Yousafzai", 6, 3, 12.0, "9780316322423",
        "The girl who stood up for education and was shot by the Taliban."),
    _b(77, "The Hitchhiker's Guide to the Galaxy", "Douglas Adams", 7, 4, 9.99, "9780345391803",
        "The Earth is demolished and one man travels the universe with a towel."),
    _b(78, "Interview with the Vampire", "Anne Rice", 8, 3, 11.99, "9780345337665",
        "A vampire tells the story of his long and lonely life."),
    _b(79, "Devotions", "Mary Oliver", 9, 3, 18.0, "9780399563249",
        "The selected poems of Mary Oliver."),
    _b(80, "Deep Work", "Cal Newport", 10, 2, 14.5, "9781455586691",
        "Rules for focused success in a distracted world."),
    _b(81, "The Girl on the Train", "Paula Hawkins", 1, 4, 11.5, "9781594634024",
        "A commuter watches a couple from the train window, until the wife goes missing."),
    _b(82, "Pachinko", "Min Jin Lee", 2, 3, 14.0, "9781455563937",
        "Four generations of a Korean family in Japan."),
    _b(83, "Robinson Crusoe", "Daniel Defoe", 3, 2, 8.0, "9780141439822",
        "A sailor spends years alone on a deserted island."),
    _b(84, "American Gods", "Neil Gaiman", 4, 3, 13.5, "9780062572233",
        "Old gods and new gods go to war across modern America."),
    _b(85, "Zen Mind, Beginner's Mind", "Shunryu Suzuki", 5, 4, 11.0, "9781590308493",
        "Short talks on Zen practice and keeping a fresh, open mind."),
    _b(86, "Elon Musk", "Ashlee Vance", 6, 2, 15.0, "9780062301253",
        "The story behind Tesla, SpaceX and one of the most talked-about founders."),
    _b(87, "Fahrenheit 451", "Ray Bradbury", 7, 4, 9.5, "9781451673319",
        "In a future where books are burned, a fireman starts to question his job."),
    _b(88, "The Haunting of Hill House", "Shirley Jackson", 8, 4, 10.0, "9780143039983",
        "Four people spend a summer in a house that seems to be alive."),
    _b(89, "Howl and Other Poems", "Allen Ginsberg", 9, 1, 9.0, "9780872860179",
        "The landmark poem of the Beat generation."),
    _b(90, "Can't Hurt Me", "David Goggins", 10, 3, 18.0, "9781544512280",
        "Mastering your mind and defying the odds."),
    _b(91, "How to Kill Your Family", "Bella Mackie", 1, 3, 11.5, "",
        "A darkly funny thriller narrated by a woman with a very long list of relatives."),
    _b(92, "Gone with the Wind", "Margaret Mitchell", 2, 1, 15.0, "9781451635621",
        "A headstrong Southern belle fights to survive the American Civil War."),
    _b(93, "Hatchet", "Gary Paulsen", 3, 4, 8.5, "9781416936473",
        "A thirteen-year-old must survive alone in the Canadian wilderness."),
    _b(94, "The Princess Bride", "William Goldman", 4, 4, 10.5, "9780156035217",
        "Pirates, true love and a farm boy turned hero."),
    _b(95, "Why Buddhism Is True", "Robert Wright", 5, 1, 15.0, "9781439195451",
        "The science and philosophy of meditation and enlightenment."),
    _b(96, "Open", "Andre Agassi", 6, 2, 14.0, "9780307388407",
        "A frank autobiography of the tennis champion."),
    _b(97, "Project Hail Mary", "Andy Weir", 7, 3, 16.0, "9780593135204",
        "A lone astronaut wakes up far from Earth with no memory and one mission: save humanity."),
    _b(98, "Carrie", "Stephen King", 8, 3, 10.5, "9780307743664",
        "A bullied teenager discovers a terrifying power."),
    _b(99, "Leaves of Grass", "Walt Whitman", 9, 2, 8.0, "9780486456768",
        "Whitman's celebration of nature, the body and democracy."),
    _b(100, "Daring Greatly", "Brene Brown", 10, 2, 13.5, "9781592408412",
        "How the courage to be vulnerable changes the way we live and love."),
  ];

  final Set<int> _favs = {};
  int _nextId = 1000;

  Future<T> _delay<T>(T v) => Future.delayed(const Duration(milliseconds: 300), () => v);

  String _catName(int id) => _cats
      .firstWhere((c) => c.id == id, orElse: () => const BookCategory(id: 0, name: ''))
      .name;

  Book _withCat(Book b) => Book(
        id: b.id,
        title: b.title,
        author: b.author,
        categoryId: b.categoryId,
        categoryName: _catName(b.categoryId),
        quantity: b.quantity,
        price: b.price,
        description: b.description,
        coverUrl: b.coverUrl,
      );

  @override
  Future<List<BookCategory>> categories() => _delay(_cats
      .map((c) => BookCategory(
            id: c.id,
            name: c.name,
            booksCount: _books.where((b) => b.categoryId == c.id).length,
          ))
      .toList());

  @override
  Future<List<Book>> books({int? categoryId, String? search}) {
    final q = (search ?? '').trim().toLowerCase();
    final res = _books.map(_withCat).where((b) {
      if (categoryId != null && b.categoryId != categoryId) return false;
      if (q.isEmpty) return true;
      return b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.categoryName.toLowerCase().contains(q);
    }).toList();
    return _delay(res);
  }

  @override
  Future<Book> book(int id) => _delay(_withCat(_books.firstWhere((b) => b.id == id)));

  @override
  Future<Book> createBook(Book b) {
    final nb = Book(
      id: _nextId++,
      title: b.title,
      author: b.author,
      categoryId: b.categoryId,
      quantity: b.quantity,
      price: b.price,
      description: b.description,
    );
    _books.add(nb);
    return _delay(_withCat(nb));
  }

  @override
  Future<Book> updateBook(Book b) {
    final i = _books.indexWhere((x) => x.id == b.id);
    if (i >= 0) {
      _books[i] = Book(
        id: b.id,
        title: b.title,
        author: b.author,
        categoryId: b.categoryId,
        quantity: b.quantity,
        price: b.price,
        description: b.description,
        coverUrl: _books[i].coverUrl,
      );
    }
    return _delay(_withCat(i >= 0 ? _books[i] : b));
  }

  @override
  Future<void> deleteBook(int id) {
    _books.removeWhere((b) => b.id == id);
    _favs.remove(id);
    return _delay(null);
  }

  @override
  Future<List<Book>> favorites() =>
      _delay(_books.where((b) => _favs.contains(b.id)).map(_withCat).toList());

  @override
  Future<void> addFavorite(int bookId) {
    _favs.add(bookId);
    return _delay(null);
  }

  @override
  Future<void> removeFavorite(int bookId) {
    _favs.remove(bookId);
    return _delay(null);
  }
}
