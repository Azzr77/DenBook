import '../../models/customer.dart';
import '../../repositories/customer_repository.dart';

class CustomerService {
  CustomerService._();

  static final CustomerService instance = CustomerService._();

  final CustomerRepository _repository = CustomerRepository.instance;

  Future<Customer> createCustomer({
    required String fullName,
    required String phone,
    String? email,
    String? idNumber,
    String? address,
    String? notes,
    double creditLimit = 0,
  }) async {
    if (fullName.trim().isEmpty) {
      throw Exception('Customer name is required.');
    }

    if (phone.trim().isEmpty) {
      throw Exception('Phone number is required.');
    }

    final customerCode = await _repository.generateCustomerCode();

    final customer = Customer(
      customerCode: customerCode,
      fullName: fullName.trim(),
      phone: phone.trim(),
      email: email?.trim(),
      idNumber: idNumber?.trim(),
      address: address?.trim(),
      notes: notes?.trim(),
      creditLimit: creditLimit,
      balance: 0,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _repository.createCustomer(customer);

    return customer;
  }

  Future<List<Customer>> getAllCustomers() {
    return _repository.getAllCustomers();
  }

  Future<List<Customer>> searchCustomers(String keyword) {
    if (keyword.trim().isEmpty) {
      return getAllCustomers();
    }

    return _repository.searchCustomers(keyword.trim());
  }

  Future<void> updateCustomer(Customer customer) async {
    final updated = customer.copyWith(
      updatedAt: DateTime.now(),
    );

    await _repository.updateCustomer(updated);
  }

  Future<void> setCustomerActive(
    int customerId,
    bool active,
  ) async {
    await _repository.setCustomerActive(
      customerId,
      active,
    );
  }

  Future<void> updateBalance(
    int customerId,
    double balance,
  ) async {
    await _repository.updateBalance(
      customerId,
      balance,
    );
  }

  Future<Customer?> getCustomer(int id) {
    return _repository.getCustomer(id);
  }

  Future<Customer?> getCustomerByCode(String code) {
    return _repository.getCustomerByCode(code);
  }
}