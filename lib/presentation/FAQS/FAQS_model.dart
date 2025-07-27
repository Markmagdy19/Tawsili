

class FAQResponse {
  final String message;
  final bool status;
  final FAQData data;

  FAQResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory FAQResponse.fromJson(Map<String, dynamic> json) {
    return FAQResponse(
      message: json['message'],
      status: json['status'],
      data: FAQData.fromJson(json['data']),
    );
  }
}

class FAQData {
  final List<FAQ> faqs;
  final Pagination pagination;

  FAQData({
    required this.faqs,
    required this.pagination,
  });

  factory FAQData.fromJson(Map<String, dynamic> json) {
    return FAQData(
      faqs: (json['faq'] as List).map((i) => FAQ.fromJson(i)).toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}


class FAQ {
  final int id;
  final String question;
  final String answer;

  FAQ({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory FAQ.fromJson(Map<String, dynamic> json) {
    return FAQ(
      id: json['id'],
      question: json['question'],
      answer: json['answer'],
    );
  }
}








class Pagination {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  Pagination({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'],
      perPage: json['per_page'],
      currentPage: json['current_page'],
      lastPage: json['last_page'],
    );
  }
}





