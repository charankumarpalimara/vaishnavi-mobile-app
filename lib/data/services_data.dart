import '../models/service_item.dart';
import '../models/category_item.dart';
import '../models/booking_item.dart';

class BusinessInfo {
  static const String name = 'Vaishnavi Beauty Services';
  static const String shortName = 'Vaishnavi Beauty';
  static const String leadArtist = 'Anusha';
  static const String title = 'Certified Bridal Makeup Artist & Beautician';
  static const String phone1 = '76808 16972';
  static const String phone2 = '96184 09290';
  static const String whatsappNumber = '917680816972';
  static const String upiNumber = '9618409290';
  static const String address =
      'Flat No: 324, 2nd Block, KCR Double Bed Rooms, Bahadurpally, Hyderabad 500043';
  static const String area = 'Bahadurpally, Hyderabad';
  static const String operatingHours = '7:00 AM – 9:00 PM (All 7 Days)';
  static const double rating = 4.94;
  static const String totalBookings = '1,200+';
  static const String experienceYears = '6+ Years';
  static const String doorstepCoverage = '15 KM radius from Bahadurpally';
}

final List<CategoryItem> kCategories = [
  const CategoryItem(
    id: 'all',
    name: 'All Services',
    description: 'Browse all salon, bridal and grooming services',
    iconKey: 'sparkles',
    imageUrl:
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'saree',
    name: 'Saree Draping',
    badge: 'Specialist',
    description: 'Flawless pleating, pinning & modern styling for all fabrics',
    iconKey: 'saree',
    imageUrl:
        'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'makeup',
    name: 'Bridal & Makeup',
    badge: 'Trending',
    description: 'HD & Waterproof bridal, party, and festive makeup looks',
    iconKey: 'brush',
    imageUrl:
        'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'hair',
    name: 'Hair Styling',
    description: 'Poola Jada, floral textured buns, curls & braids',
    iconKey: 'hair',
    imageUrl:
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'packages',
    name: 'Combos & Bridal',
    badge: 'Save 30%',
    description: 'Curated bundles for brides, bridesmaids & party events',
    iconKey: 'gift',
    imageUrl:
        'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'facial',
    name: 'Facial & Glow',
    description: 'Glow facials, anti-tan cleanups with branded kits',
    iconKey: 'facial',
    imageUrl:
        'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'waxing',
    name: 'Waxing & Threading',
    description: 'Hygienic single-use wax cartridges & painless threading',
    iconKey: 'waxing',
    imageUrl:
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=400&q=80',
  ),
  const CategoryItem(
    id: 'hands-feet',
    name: 'Mani & Pedi',
    description: 'Relaxing foot spas, nail cut & file with soothing massage',
    iconKey: 'hands',
    imageUrl:
        'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?auto=format&fit=crop&w=400&q=80',
  ),
];

final List<ServiceItem> kServices = [
  // Saree Draping
  const ServiceItem(
    id: 'saree-box-pleats',
    title: 'Classic Box Pleats Saree Draping',
    categoryId: 'saree',
    categoryName: 'Saree Draping',
    price: 399,
    originalPrice: 599,
    durationMinutes: 25,
    rating: 4.96,
    reviewsCount: 230,
    badge: 'Best Seller',
    imageUrl:
        'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=600&q=80',
    description:
        'Crisp, neat box-pleated pallu and waist pleats that stay firmly pinned and comfortable for 12+ hours.',
    inclusions: [
      'Waist pleat calibration to match height',
      'Box pleat ironing & pinning',
      'Pallu secure pin-up with safety pins included',
      'Comfortable movement testing',
    ],
  ),
  const ServiceItem(
    id: 'saree-silk-bridal',
    title: 'South Indian Bridal Silk Saree Draping',
    categoryId: 'saree',
    categoryName: 'Saree Draping',
    price: 599,
    originalPrice: 899,
    durationMinutes: 35,
    rating: 4.98,
    reviewsCount: 310,
    badge: 'Bridal Pick',
    imageUrl:
        'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=600&q=80',
    description:
        'Heavy Kanchipuram silk saree draping with precision front pleats, kamarbandh styling, and non-slip safety pins.',
    inclusions: [
      'Heavy border crease alignment',
      'Kamarbandh / Oddiyanam setting',
      'Shoulder drape fixation',
      'Free pre-pleating guidance',
    ],
  ),
  const ServiceItem(
    id: 'saree-lehenga-dupatta',
    title: 'Lehenga Dupatta Styling & Double Draping',
    categoryId: 'saree',
    categoryName: 'Saree Draping',
    price: 349,
    originalPrice: 499,
    durationMinutes: 20,
    rating: 4.92,
    reviewsCount: 145,
    imageUrl:
        'https://images.unsplash.com/photo-1609357605129-26f69add5d6e?auto=format&fit=crop&w=600&q=80',
    description:
        'Modern cowl, Gujarati cross-pallu, or royal double dupatta draping for reception and sangeet lehengas.',
    inclusions: [
      'Single or double dupatta placement',
      'Waist tucking & hip brooch fix',
      'Head veil / dupatta pin-up',
    ],
  ),
  const ServiceItem(
    id: 'saree-pre-pleat',
    title: 'Pre-Pleating & Ironing (Bring Saree in Advance)',
    categoryId: 'saree',
    categoryName: 'Saree Draping',
    price: 249,
    originalPrice: 350,
    durationMinutes: 20,
    rating: 4.9,
    reviewsCount: 98,
    imageUrl:
        'https://images.unsplash.com/photo-1583391733956-3750e0ff4e8b?auto=format&fit=crop&w=600&q=80',
    description:
        'Pre-pleated and steam-ironed saree folded into a ready-to-wear bundle. Slip it on in under 3 minutes on event day!',
    inclusions: [
      'Measurement-based pleat folding',
      'Steam iron crease locking',
      'Hanger pack ready for pickup/delivery',
    ],
  ),

  // Bridal & Makeup
  const ServiceItem(
    id: 'makeup-hd-bridal',
    title: 'Signature HD Muhurtham Bridal Makeup',
    categoryId: 'makeup',
    categoryName: 'Bridal & Makeup',
    price: 4999,
    originalPrice: 6999,
    durationMinutes: 120,
    rating: 4.99,
    reviewsCount: 420,
    badge: 'Bride Favorite',
    imageUrl:
        'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?auto=format&fit=crop&w=600&q=80',
    description:
        'Flawless, sweat-proof HD bridal glam tailored for high-humidity Telugu wedding muhurthams. Includes lashes and lenses.',
    inclusions: [
      'Skin prep & hydration primer',
      'HD foundation & contouring (Kryolan/PAC/MAC)',
      'Waterproof eye makeup with 3D mink lashes',
      'Transfer-proof matte lipstick',
      'Setting spray with 14-hour lock',
    ],
  ),
  const ServiceItem(
    id: 'makeup-party-glam',
    title: 'Party & Engagement Glam Makeup',
    categoryId: 'makeup',
    categoryName: 'Bridal & Makeup',
    price: 1999,
    originalPrice: 2999,
    durationMinutes: 60,
    rating: 4.93,
    reviewsCount: 180,
    badge: 'Popular',
    imageUrl:
        'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=600&q=80',
    description:
        'Subtle, camera-ready party makeup for engagement, reception, sangeet, or birthday events.',
    inclusions: [
      'Skin correction & base matching',
      'Smokey or soft shimmer eye shadow',
      'Contour, blush & highlighter glow',
      'Complementary false eyelashes',
    ],
  ),

  // Hair Styling
  const ServiceItem(
    id: 'hair-poola-jada',
    title: 'Traditional South Indian Poola Jada & Braid',
    categoryId: 'hair',
    categoryName: 'Hair Styling',
    price: 1499,
    originalPrice: 1999,
    durationMinutes: 45,
    rating: 4.97,
    reviewsCount: 260,
    badge: 'Muhurtham Must',
    imageUrl:
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=600&q=80',
    description:
        'Long traditional south Indian braid decorated with floral billalu, fresh veni, and billa attachments.',
    inclusions: [
      'Braid extension attachment if needed',
      'Fresh floral veni pin-up',
      'Billa / Net jada fixation',
      'Kemp stone ornaments placement',
    ],
  ),
  const ServiceItem(
    id: 'hair-textured-bun',
    title: 'Messy Floral Textured Bun / Reception Updo',
    categoryId: 'hair',
    categoryName: 'Hair Styling',
    price: 899,
    originalPrice: 1299,
    durationMinutes: 35,
    rating: 4.94,
    reviewsCount: 154,
    imageUrl:
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=600&q=80',
    description:
        'Elegant reception bun with soft face-framing tendrils and baby breath flowers.',
    inclusions: [
      'Heat protectant serum & blow curl',
      'Bun stuffing for fullness',
      'Flower insertion & freeze spray',
    ],
  ),

  // Packages & Combos
  const ServiceItem(
    id: 'combo-party-trio',
    title: 'Party Ready Trio (Makeup + Hair + Saree)',
    categoryId: 'packages',
    categoryName: 'Combos & Bridal',
    price: 2799,
    originalPrice: 3899,
    durationMinutes: 90,
    rating: 4.98,
    reviewsCount: 340,
    badge: 'Save ₹1,100',
    imageUrl:
        'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=600&q=80',
    description:
        'Complete look bundle! Party makeup, any hairstyle of your choice, and expert saree draping in one seamless appointment.',
    inclusions: [
      'Party makeup with lashes',
      'Hairstyle (Bun, Curls, or Braid)',
      'Box pleat or silk saree draping',
    ],
  ),

  // Facials
  const ServiceItem(
    id: 'facial-gold-radiance',
    title: 'Shahnaz Husain 24K Gold Radiance Facial',
    categoryId: 'facial',
    categoryName: 'Facial & Glow',
    price: 1299,
    originalPrice: 1899,
    durationMinutes: 60,
    rating: 4.92,
    reviewsCount: 175,
    imageUrl:
        'https://images.unsplash.com/photo-1516914943479-89db7d9ae7f2?auto=format&fit=crop&w=600&q=80',
    description:
        'Revitalizing gold scrub, massage cream, gold gel and peel-off mask for instant bridal luminosity.',
    inclusions: [
      'Deep pore cleansing & ozone steam',
      'Gold foil scrub & blackhead removal',
      '15-minute lymphatic facial massage',
      '24K gold peel-off mask',
    ],
  ),
  const ServiceItem(
    id: 'facial-o3-bridal',
    title: 'O3+ Bridal Glow & Tan Removal Facial',
    categoryId: 'facial',
    categoryName: 'Facial & Glow',
    price: 1699,
    originalPrice: 2499,
    durationMinutes: 75,
    rating: 4.95,
    reviewsCount: 210,
    badge: 'Tan Eraser',
    imageUrl:
        'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=600&q=80',
    description:
        'Specialized O3+ formulation targeting stubborn sun tanning and uneven skin tone.',
    inclusions: [
      'O3+ whitening cleasner & enzyme peel',
      'Micro-massage brightening tonic',
      'Rubber peel-off alginate mask',
      'SPF 50 protective finish',
    ],
  ),

  // Waxing & Threading
  const ServiceItem(
    id: 'wax-full-body-honey',
    title: 'Full Arms + Full Legs + Underarms Honey Wax',
    categoryId: 'waxing',
    categoryName: 'Waxing & Threading',
    price: 599,
    originalPrice: 899,
    durationMinutes: 45,
    rating: 4.91,
    reviewsCount: 160,
    imageUrl:
        'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=600&q=80',
    description:
        'Gentle honey wax for smooth, silky hair-free skin with post-wax soothing gel.',
    inclusions: [
      'Full arms & underarms',
      'Full legs',
      'After-wax cooling aloe mist',
    ],
  ),
  const ServiceItem(
    id: 'thread-eyebrows-upperlip',
    title: 'Eyebrow Shaping + Upper Lip + Forehead Threading',
    categoryId: 'waxing',
    categoryName: 'Waxing & Threading',
    price: 99,
    originalPrice: 150,
    durationMinutes: 15,
    rating: 4.96,
    reviewsCount: 512,
    imageUrl:
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=600&q=80',
    description:
        'Precise organic thread shaping matching your natural facial bone structure.',
    inclusions: [
      'Custom eyebrow shaping',
      'Upper lip threading',
      'Forehead clean-up',
      'Cooling astringent dab',
    ],
  ),
];

final List<BookingItem> kInitialBookings = [
  const BookingItem(
    id: 'VB-101',
    clientName: 'Pooja Reddy',
    phone: '9876543210',
    serviceType: ServiceDeliveryType.homeVisit,
    address: 'Flat 304, Block B, KCR Double Bed Rooms, Bahadurpally',
    date: 'Today, 10 Nov',
    timeSlot: '10:00 AM - 12:00 PM',
    services: [
      BookingServiceLine(
          title: 'Classic Box Pleats Saree Draping', price: 399, quantity: 1),
      BookingServiceLine(
          title: 'Signature HD Muhurtham Bridal Makeup',
          price: 4999,
          quantity: 1),
    ],
    totalAmount: 5398,
    status: BookingStatus.pending,
    notes: 'Bride sister, needs neat box pleats and subtle peach makeup',
    createdAt: '10 mins ago',
  ),
  const BookingItem(
    id: 'VB-102',
    clientName: 'Sravani K.',
    phone: '9988776655',
    serviceType: ServiceDeliveryType.homeVisit,
    address: 'Villa 14, Near Mallampet Road, Bahadurpally',
    date: 'Today, 10 Nov',
    timeSlot: '02:00 PM - 04:00 PM',
    services: [
      BookingServiceLine(
          title: 'Party Ready Trio (Makeup + Hair + Saree)',
          price: 2799,
          quantity: 1),
    ],
    totalAmount: 2799,
    status: BookingStatus.confirmed,
    notes: 'Reception party at 7 PM',
    createdAt: '1 hour ago',
  ),
  const BookingItem(
    id: 'VB-103',
    clientName: 'Divya Varma',
    phone: '9123456789',
    serviceType: ServiceDeliveryType.studioVisit,
    address: 'Visiting Studio: Flat 324, 2nd Block, KCR Bahadurpally',
    date: 'Tomorrow, 11 Nov',
    timeSlot: '08:00 AM - 10:00 AM',
    services: [
      BookingServiceLine(
          title: 'South Indian Bridal Poola Jada & Braid',
          price: 1499,
          quantity: 1),
      BookingServiceLine(
          title: 'South Indian Bridal Silk Saree Draping',
          price: 599,
          quantity: 1),
    ],
    totalAmount: 2098,
    status: BookingStatus.confirmed,
    notes: 'Bringing own fresh poola jada flowers',
    createdAt: '3 hours ago',
  ),
  const BookingItem(
    id: 'VB-104',
    clientName: 'Lavanya M.',
    phone: '9012345678',
    serviceType: ServiceDeliveryType.homeVisit,
    address: 'House 52, Bowrampet Near Gram Panchayat',
    date: 'Yesterday',
    timeSlot: '04:00 PM - 06:00 PM',
    services: [
      BookingServiceLine(
          title: 'Shahnaz Husain 24K Gold Radiance Facial',
          price: 1299,
          quantity: 1),
      BookingServiceLine(
          title: 'Full Arms + Full Legs + Underarms Honey Wax',
          price: 599,
          quantity: 1),
    ],
    totalAmount: 1898,
    status: BookingStatus.completed,
    createdAt: 'Yesterday',
  ),
];

