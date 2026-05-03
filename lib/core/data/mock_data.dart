// Mock data for Phase 1 scaffolding — replace with real Firestore calls later
import '../../features/categories/data/models/category_model.dart';
import '../../features/topics/data/models/topic_model.dart';
import '../../features/items/data/models/item_model.dart';
import '../../features/leaderboard/data/models/leaderboard_entry_model.dart';

class MockData {
  MockData._();

  static final categories = [
    const CategoryModel(
      id: 'adventure',
      name: 'Adventure',
      slug: 'adventure',
      icon: 'terrain',
      coverImageUrl:
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
      order: 0,
      itemCount: 42,
    ),
    const CategoryModel(
      id: 'travel',
      name: 'Travel',
      slug: 'travel',
      icon: 'flight',
      coverImageUrl:
          'https://images.unsplash.com/photo-1488085061387-422e29b40080?w=800',
      order: 1,
      itemCount: 63,
    ),
    const CategoryModel(
      id: 'food',
      name: 'Food & Drink',
      slug: 'food',
      icon: 'restaurant',
      coverImageUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      order: 2,
      itemCount: 28,
    ),
    const CategoryModel(
      id: 'culture',
      name: 'Culture',
      slug: 'culture',
      icon: 'museum',
      coverImageUrl:
          'https://images.unsplash.com/photo-1499781350541-7783f6c6a0c8?w=800',
      order: 3,
      itemCount: 35,
    ),
    const CategoryModel(
      id: 'skills',
      name: 'Skills',
      slug: 'skills',
      icon: 'school',
      coverImageUrl:
          'https://images.unsplash.com/photo-1516979187457-637abb4f9353?w=800',
      order: 4,
      itemCount: 20,
    ),
    const CategoryModel(
      id: 'wellness',
      name: 'Wellness',
      slug: 'wellness',
      icon: 'spa',
      coverImageUrl:
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
      order: 5,
      itemCount: 17,
    ),
  ];

  static final topics = {
    'adventure': [
      const TopicModel(
        id: 'mountains',
        categoryId: 'adventure',
        name: 'Mountains',
        description: 'Scale peaks and conquer heights.',
        coverImageUrl:
            'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800',
        isPremium: false,
        order: 0,
        itemCount: 12,
      ),
      const TopicModel(
        id: 'water-sports',
        categoryId: 'adventure',
        name: 'Water Sports',
        description: 'Dive, surf and sail.',
        coverImageUrl:
            'https://images.unsplash.com/photo-1530870110042-98b2cb110834?w=800',
        isPremium: true,
        order: 1,
        itemCount: 9,
      ),
    ],
    'travel': [
      const TopicModel(
        id: 'india-wonders',
        categoryId: 'travel',
        name: 'India Wonders',
        description: "India's must-see destinations.",
        coverImageUrl:
            'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
        isPremium: false,
        order: 0,
        itemCount: 18,
      ),
      const TopicModel(
        id: 'world-heritage',
        categoryId: 'travel',
        name: 'World Heritage Sites',
        description: 'UNESCO-listed bucket list.',
        coverImageUrl:
            'https://images.unsplash.com/photo-1499856871958-5b9357976b82?w=800',
        isPremium: true,
        order: 1,
        itemCount: 22,
      ),
    ],
  };

  static final items = [
    const ItemModel(
      id: 'everest-base-camp',
      categoryId: 'adventure',
      topicId: 'mountains',
      title: 'Trek to Everest Base Camp',
      description:
          'Walk in the footsteps of legends to the base of the world\'s highest mountain at 5,364m. '
          'A 12-day round trip from Lukla through Sherpa villages, rhododendron forests, and '
          'high-altitude plateaus. **No technical climbing required.**',
      imageUrls: [
        'https://images.unsplash.com/photo-1569366190954-a8c31a8c7e65?w=1600',
        'https://images.unsplash.com/photo-1508193638397-1c4234db14d8?w=1600',
      ],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1569366190954-a8c31a8c7e65?w=400',
      tags: ['trekking', 'nepal', 'mountains', 'challenging', 'solo'],
      difficulty: Difficulty.challenging,
      estimatedCostInr: 150000,
      estimatedDurationDays: 14,
      location: ItemLocation(
        country: 'Nepal',
        region: 'Khumbu',
        lat: 27.9881,
        lng: 86.9250,
      ),
      likeCount: 1842,
      completionCount: 234,
      saveCount: 5621,
      rarityScore: 2.8,
    ),
    const ItemModel(
      id: 'bungee-rishikesh',
      categoryId: 'adventure',
      topicId: 'mountains',
      title: 'Bungee Jump in Rishikesh',
      description:
          'Leap from a 83-meter platform over the Ganga river at India\'s highest bungee jump. '
          'Feel the earth drop away in a second of pure freedom.',
      imageUrls: [
        'https://images.unsplash.com/photo-1601024445121-e5b82f020549?w=1600',
      ],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1601024445121-e5b82f020549?w=400',
      tags: ['adventure', 'india', 'rishikesh', 'adrenaline'],
      difficulty: Difficulty.moderate,
      estimatedCostInr: 3500,
      estimatedDurationDays: 1,
      location: ItemLocation(
        country: 'India',
        region: 'Uttarakhand',
        lat: 30.0869,
        lng: 78.2676,
      ),
      likeCount: 3241,
      completionCount: 1890,
      saveCount: 8942,
      rarityScore: 1.2,
    ),
    const ItemModel(
      id: 'taj-mahal',
      categoryId: 'travel',
      topicId: 'india-wonders',
      title: 'Watch Sunrise at the Taj Mahal',
      description:
          'Arrive before dawn and witness the white marble shift from grey to pink to blinding white '
          'as the sun rises over the Yamuna. One of humanity\'s greatest monuments to love.',
      imageUrls: [
        'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=1600',
      ],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=400',
      tags: ['india', 'heritage', 'agra', 'iconic'],
      difficulty: Difficulty.easy,
      estimatedCostInr: 2000,
      estimatedDurationDays: 1,
      location: ItemLocation(
        country: 'India',
        region: 'Uttar Pradesh',
        lat: 27.1751,
        lng: 78.0421,
      ),
      likeCount: 6821,
      completionCount: 4320,
      saveCount: 12400,
      rarityScore: 0.8,
    ),
    const ItemModel(
      id: 'northern-lights',
      categoryId: 'travel',
      topicId: 'world-heritage',
      title: 'See the Northern Lights',
      description:
          'Chase the Aurora Borealis across Lapland, Iceland, or northern Norway. '
          'Nature\'s most spectacular light show is best viewed between September and March.',
      imageUrls: [
        'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=1600',
      ],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=400',
      tags: ['nature', 'europe', 'arctic', 'bucket-list'],
      difficulty: Difficulty.easy,
      estimatedCostInr: 200000,
      estimatedDurationDays: 5,
      location: ItemLocation(
        country: 'Norway',
        region: 'Tromsø',
        lat: 69.6492,
        lng: 18.9553,
      ),
      likeCount: 9243,
      completionCount: 892,
      saveCount: 21300,
      rarityScore: 3.5,
    ),
  ];

  static final leaderboard = [
    const LeaderboardEntryModel(
      uid: 'user1',
      displayName: 'Aryan Kapoor',
      photoUrl: 'https://i.pravatar.cc/150?img=1',
      city: 'Mumbai',
      country: 'India',
      score: 142.5,
      doneCount: 38,
    ),
    const LeaderboardEntryModel(
      uid: 'user2',
      displayName: 'Priya Sharma',
      photoUrl: 'https://i.pravatar.cc/150?img=5',
      city: 'Bangalore',
      country: 'India',
      score: 128.3,
      doneCount: 31,
    ),
    const LeaderboardEntryModel(
      uid: 'user3',
      displayName: 'Rahul Verma',
      photoUrl: 'https://i.pravatar.cc/150?img=8',
      city: 'Delhi',
      country: 'India',
      score: 115.7,
      doneCount: 29,
    ),
    const LeaderboardEntryModel(
      uid: 'user4',
      displayName: 'Sneha Iyer',
      photoUrl: 'https://i.pravatar.cc/150?img=9',
      city: 'Chennai',
      country: 'India',
      score: 98.2,
      doneCount: 24,
    ),
    const LeaderboardEntryModel(
      uid: 'user5',
      displayName: 'Vikram Singh',
      photoUrl: 'https://i.pravatar.cc/150?img=12',
      city: 'Jaipur',
      country: 'India',
      score: 87.4,
      doneCount: 21,
    ),
  ];
}
