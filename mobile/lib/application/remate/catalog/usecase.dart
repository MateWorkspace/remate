import '../../../domain/contracts/repository/brand.dart';
import '../../../domain/contracts/repository/brand_family_protocol.dart';
import '../../../domain/contracts/repository/button.dart';
import '../../../domain/contracts/repository/family.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/repository/protocol.dart';
import '../../../domain/contracts/repository/protocol_state.dart';
import '../../../domain/contracts/repository/state.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/protocol_view.dart';
import '../../../domain/models/schema/brand.dart';
import '../../../domain/models/schema/button.dart';
import '../../../domain/models/schema/family.dart';
import '../../../domain/models/schema/protocol.dart';
import '../../../domain/models/schema/state.dart';
import '../../../domain/usecases/remate/catalog.dart';

final class CatalogUsecase implements Catalog {
  const CatalogUsecase({
    required this.logger,
    required this.brandRepository,
    required this.familyRepository,
    required this.protocolRepository,
    required this.brandFamilyProtocolRepository,
    required this.buttonRepository,
    required this.stateRepository,
    required this.protocolStateRepository,
  });

  final Logger logger;
  final BrandRepository brandRepository;
  final FamilyRepository familyRepository;
  final ProtocolRepository protocolRepository;
  final BrandFamilyProtocolRepository brandFamilyProtocolRepository;
  final ButtonRepository buttonRepository;
  final StateRepository stateRepository;
  final ProtocolStateRepository protocolStateRepository;

  static const _tag = 'CatalogUsecase';

  @override
  Future<Page<Brand>> listBrands(PageRequest request) async {
    try {
      return await brandRepository.list(request);
    } catch (error) {
      logger.error(
        '$_tag/listBrands',
        'Failed to list brands',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Brand>> searchBrands(String query, PageRequest request) async {
    try {
      return await brandRepository.search(query, request);
    } catch (error) {
      logger.error(
        '$_tag/searchBrands',
        'Failed to search brands',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Brand?> readBrand(int id) async {
    try {
      return await brandRepository.read(id);
    } catch (error) {
      logger.error(
        '$_tag/readBrand',
        'Failed to read brand',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Brand?> readBrandBySlug(String slug) async {
    try {
      return await brandRepository.readBySlug(slug);
    } catch (error) {
      logger.error(
        '$_tag/readBrandBySlug',
        'Failed to read brand by slug',
        meta: {'slug': slug, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Family>> listFamilies(PageRequest request) async {
    try {
      return await familyRepository.list(request);
    } catch (error) {
      logger.error(
        '$_tag/listFamilies',
        'Failed to list families',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Family>> searchFamilies(String query, PageRequest request) async {
    try {
      return await familyRepository.search(query, request);
    } catch (error) {
      logger.error(
        '$_tag/searchFamilies',
        'Failed to search families',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Family?> readFamily(int id) async {
    try {
      return await familyRepository.read(id);
    } catch (error) {
      logger.error(
        '$_tag/readFamily',
        'Failed to read family',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Family?> readFamilyBySlug(String slug) async {
    try {
      return await familyRepository.readBySlug(slug);
    } catch (error) {
      logger.error(
        '$_tag/readFamilyBySlug',
        'Failed to read family by slug',
        meta: {'slug': slug, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Protocol>> listProtocols(PageRequest request) async {
    try {
      return await protocolRepository.list(request);
    } catch (error) {
      logger.error(
        '$_tag/listProtocols',
        'Failed to list protocols',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Protocol>> searchProtocols(
    String query,
    PageRequest request,
  ) async {
    try {
      return await protocolRepository.search(query, request);
    } catch (error) {
      logger.error(
        '$_tag/searchProtocols',
        'Failed to search protocols',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Protocol?> readProtocol(int id) async {
    try {
      return await protocolRepository.read(id);
    } catch (error) {
      logger.error(
        '$_tag/readProtocol',
        'Failed to read protocol',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Protocol?> readProtocolByCode(String code) async {
    try {
      return await protocolRepository.readByCode(code);
    } catch (error) {
      logger.error(
        '$_tag/readProtocolByCode',
        'Failed to read protocol by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolView?> readProtocolView(int id) async {
    try {
      return await protocolRepository.readView(id);
    } catch (error) {
      logger.error(
        '$_tag/readProtocolView',
        'Failed to read protocol view',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<ProtocolView?> readProtocolViewByCode(String code) async {
    try {
      return await protocolRepository.readViewByCode(code);
    } catch (error) {
      logger.error(
        '$_tag/readProtocolViewByCode',
        'Failed to read protocol view by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<List<ProtocolStateView>> readProtocolStates(int protocolId) async {
    try {
      final states = <ProtocolStateView>[];
      var page = 1;
      while (true) {
        final result = await protocolStateRepository.list(
          PageRequest(page: page, pageSize: 100),
          protocolId: protocolId,
        );
        states.addAll(result.items);
        if (!result.hasNext) {
          return states;
        }
        page++;
      }
    } catch (error) {
      logger.error(
        '$_tag/readProtocolStates',
        'Failed to read protocol states',
        meta: {'protocolId': protocolId, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<BrandFamilyProtocolView>> listBrandFamilyProtocols(
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
  }) async {
    try {
      return await brandFamilyProtocolRepository.list(
        request,
        brandId: brandId,
        familyId: familyId,
        protocolId: protocolId,
      );
    } catch (error) {
      logger.error(
        '$_tag/listBrandFamilyProtocols',
        'Failed to list brand family protocols',
        meta: {
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<BrandFamilyProtocolView>> searchBrandFamilyProtocols(
    String query,
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
  }) async {
    try {
      const allRequest = PageRequest(pageSize: 500);
      final all = <BrandFamilyProtocolView>[];
      var page = 1;
      while (true) {
        final result = await brandFamilyProtocolRepository.list(
          PageRequest(page: page, pageSize: allRequest.pageSize),
          brandId: brandId,
          familyId: familyId,
          protocolId: protocolId,
        );
        all.addAll(result.items);
        if (!result.hasNext) break;
        page++;
      }
      final needle = query.trim().toLowerCase();
      final filtered = needle.isEmpty
          ? all
          : all.where((view) {
              return view.brand.name.toLowerCase().contains(needle) ||
                  view.brand.slug.toLowerCase().contains(needle) ||
                  view.family.name.toLowerCase().contains(needle) ||
                  view.family.slug.toLowerCase().contains(needle) ||
                  view.protocol.name.toLowerCase().contains(needle) ||
                  view.protocol.code.toLowerCase().contains(needle);
            }).toList();
      final start = request.offset;
      final items = start >= filtered.length
          ? <BrandFamilyProtocolView>[]
          : filtered.skip(start).take(request.pageSize).toList(growable: false);
      return Page(items: items, total: filtered.length, request: request);
    } catch (error) {
      logger.error(
        '$_tag/searchBrandFamilyProtocols',
        'Failed to search brand family protocols',
        meta: {
          'query': query,
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<BrandFamilyProtocolView?> readBrandFamilyProtocol({
    required int brandId,
    required int familyId,
    required int protocolId,
  }) async {
    try {
      return await brandFamilyProtocolRepository.read(
        brandId: brandId,
        familyId: familyId,
        protocolId: protocolId,
      );
    } catch (error) {
      logger.error(
        '$_tag/readBrandFamilyProtocol',
        'Failed to read brand family protocol',
        meta: {
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Button>> listButtons(PageRequest request) async {
    try {
      return await buttonRepository.list(request);
    } catch (error) {
      logger.error(
        '$_tag/listButtons',
        'Failed to list buttons',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Button>> searchButtons(String query, PageRequest request) async {
    try {
      return await buttonRepository.search(query, request);
    } catch (error) {
      logger.error(
        '$_tag/searchButtons',
        'Failed to search buttons',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Button?> readButton(int id) async {
    try {
      return await buttonRepository.read(id);
    } catch (error) {
      logger.error(
        '$_tag/readButton',
        'Failed to read button',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Button?> readButtonByCode(String code) async {
    try {
      return await buttonRepository.readByCode(code);
    } catch (error) {
      logger.error(
        '$_tag/readButtonByCode',
        'Failed to read button by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<State>> listStates(PageRequest request) async {
    try {
      return await stateRepository.list(request);
    } catch (error) {
      logger.error(
        '$_tag/listStates',
        'Failed to list states',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<State>> searchStates(String query, PageRequest request) async {
    try {
      return await stateRepository.search(query, request);
    } catch (error) {
      logger.error(
        '$_tag/searchStates',
        'Failed to search states',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<State?> readState(int id) async {
    try {
      return await stateRepository.read(id);
    } catch (error) {
      logger.error(
        '$_tag/readState',
        'Failed to read state',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<State?> readStateByCode(String code) async {
    try {
      return await stateRepository.readByCode(code);
    } catch (error) {
      logger.error(
        '$_tag/readStateByCode',
        'Failed to read state by code',
        meta: {'code': code, 'error': error.toString()},
      );
      rethrow;
    }
  }
}
