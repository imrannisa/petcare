class BreedCareRecommendation {
  final String breed;
  final String exercise;
  final String nutrition;
  final String grooming;
  final String health;

  BreedCareRecommendation({
    required this.breed,
    required this.exercise,
    required this.nutrition,
    required this.grooming,
    required this.health,
  });
}

class BreedCareRecommendationService {
  static BreedCareRecommendation getRecommendation(String breed) {
    final normalizedBreed = breed.toLowerCase().trim();

    final recommendations = <String, BreedCareRecommendation>{
      'chihuahua': BreedCareRecommendation(
        breed: breed,
        exercise: 'Küçük ırk olduğu için kısa ama düzenli yürüyüşler yeterlidir.',
        nutrition: 'Küçük ırklara özel, porsiyon kontrollü mama tercih edilmelidir.',
        grooming: 'Tüy yapısına göre haftada birkaç kez tarama yapılabilir.',
        health: 'Diş sağlığı ve eklem hassasiyetleri düzenli kontrol edilmelidir.',
      ),
      'toy terrier': BreedCareRecommendation(
        breed: breed,
        exercise: 'Enerjik bir ırktır. Günlük kısa yürüyüşler ve oyun aktiviteleri önerilir.',
        nutrition: 'Küçük ırklar için dengeli protein içeren mama kullanılmalıdır.',
        grooming: 'Kısa tüylü olduğu için haftalık tarama genellikle yeterlidir.',
        health: 'Diz kapağı ve diş sağlığı düzenli veteriner kontrollerinde takip edilmelidir.',
      ),
      'golden retriever': BreedCareRecommendation(
        breed: breed,
        exercise: 'Aktif bir ırktır. Günlük uzun yürüyüş ve oyun ihtiyacı yüksektir.',
        nutrition: 'Kilo almaya yatkın olduğu için porsiyon kontrolü önemlidir.',
        grooming: 'Yoğun tüy yapısı nedeniyle haftada birkaç kez taranmalıdır.',
        health: 'Kalça displazisi ve kulak enfeksiyonlarına karşı düzenli kontrol önerilir.',
      ),
      'labrador retriever': BreedCareRecommendation(
        breed: breed,
        exercise: 'Yüksek enerjili bir ırktır. Günlük egzersiz ihtiyacı fazladır.',
        nutrition: 'İştahlı bir ırk olduğu için mama miktarı dikkatli ayarlanmalıdır.',
        grooming: 'Kısa tüylerine rağmen düzenli tarama tüy dökülmesini azaltır.',
        health: 'Obezite, eklem ve kalça problemleri açısından takip edilmelidir.',
      ),
      'weimaraner': BreedCareRecommendation(
        breed: breed,
        exercise: 'Çok aktif bir ırktır. Uzun yürüyüş, koşu ve oyun aktivitelerine ihtiyaç duyar.',
        nutrition: 'Enerji ihtiyacına uygun, kaliteli protein içeren mama tercih edilmelidir.',
        grooming: 'Kısa tüylü olduğu için haftalık tarama yeterlidir.',
        health: 'Mide dönmesi ve eklem problemleri açısından dikkatli olunmalıdır.',
      ),
      'pomeranian': BreedCareRecommendation(
        breed: breed,
        exercise: 'Küçük ama hareketli bir ırktır. Günlük kısa yürüyüşler yeterlidir.',
        nutrition: 'Küçük ırklara uygun mama ve kontrollü porsiyon önerilir.',
        grooming: 'Yoğun tüy yapısı nedeniyle düzenli tarama gerekir.',
        health: 'Diş sağlığı ve solunum hassasiyetleri takip edilmelidir.',
      ),
    };

    return recommendations[normalizedBreed] ??
        BreedCareRecommendation(
          breed: breed,
          exercise: 'Günlük düzenli yürüyüş ve oyun aktiviteleri önerilir.',
          nutrition: 'Yaşına, kilosuna ve aktivite düzeyine uygun dengeli mama tercih edilmelidir.',
          grooming: 'Tüy yapısına göre düzenli tarama ve temizlik yapılmalıdır.',
          health: 'Aşı, parazit uygulaması ve veteriner kontrolleri aksatılmamalıdır.',
        );
  }
}