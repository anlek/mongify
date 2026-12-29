require 'spec_helper'

describe Mongify::CLI::Application do
  context "execute!" do
    it "should return a 0" do
      @application = Mongify::CLI::Application.new()
      Mongify::Configuration.out_stream = nil
      @application.execute!.should == 0
    end

    it "should return a 1 on error" do
      @application = Mongify::CLI::Application.new(["door"])
      Mongify::Configuration.out_stream = nil
      @application.execute!.should == 1
    end

    context "check" do
      before(:each) do
        Mongify::Database::SqlConnection.any_instance.stub(:has_connection?).and_return(true)
        Mongify::Database::NoSqlConnection.any_instance.stub(:has_connection?).and_return(true)
        @application = Mongify::CLI::Application.new(["check", "spec/files/base_configuration.rb"])
        Mongify::Configuration.out_stream = nil
      end

      it "should return a 0 if both connections work" do
        @application.execute!.should == 0
      end

      it "should return a 1 if a connection fails" do
        Mongify::Database::NoSqlConnection.any_instance.stub(:has_connection?).and_return(false)
        $stderr.should_receive(:puts).with("Error: NoSQL connection failed: could not reach the database")
        @application.execute!.should == 1
      end
    end
  end

end
