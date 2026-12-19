module Victor
  # Handles conversion from a Hash of attributes, to an XML string or
  # a CSS string.
  class Attributes
    DASHED_KEYS_LIMIT = 500
    DASHED_KEYS = {}

    attr_reader :attributes

    # Non-main Ractors cannot touch the shared constant, so they get their own cache
    def self.dashed_key(key)
      cache = Ractor.current == Ractor.main ? DASHED_KEYS : (Ractor.current[:victor_dashed_keys] ||= {})
      cache.fetch(key) do
        dashed = key.to_s.tr('_', '-').freeze
        cache[key] = dashed if cache.size < DASHED_KEYS_LIMIT
        dashed
      end
    end

    def initialize(attributes = {})
      @attributes = attributes
    end

    def to_s
      mapped = attributes.map do |key, value|
        key = Attributes.dashed_key key

        case value
        when Hash
          style = Attributes.new(value).to_style
          "#{key}=\"#{style}\""
        when Array
          "#{key}=\"#{value.join ' '}\""
        when Integer, Float
          "#{key}=\"#{value}\""
        else
          "#{key}=#{value.to_s.encode(xml: :attr)}"
        end
      end

      mapped.join ' '
    end

    def to_style
      mapped = attributes.map do |key, value|
        key = Attributes.dashed_key key
        "#{key}:#{value}"
      end

      mapped.join '; '
    end

    def [](key)
      attributes[key]
    end

    def []=(key, value)
      attributes[key] = value
    end
  end
end
