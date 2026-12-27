String paymentProviderName(String provider) {
  return switch (provider) {
    'vodacom_m_pesa' => 'M-Pesa',
    'airtel_money' => 'Airtel Money',
    'mixx_by_yas' => 'Mixx by Yas',
    _ => provider.replaceAll('_', ' '),
  };
}
